package com.debtpulse.scheduler;
import com.debtpulse.enums.NotifCategory;
import com.debtpulse.enums.SettlementStatus;
import com.debtpulse.repository.SettlementProposalRepository;
import com.debtpulse.service.NotificationService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
@Component
public class SettlementExpiryScheduler {
    private static final Logger log = LoggerFactory.getLogger(SettlementExpiryScheduler.class);
    private final SettlementProposalRepository repo;
    private final NotificationService notifService;
    public SettlementExpiryScheduler(SettlementProposalRepository r, NotificationService n) { repo=r; notifService=n; }
    @Scheduled(cron = "0 0 1 * * ?")
    @Transactional
    public void expireSettlements() {
        var expired = repo.findByStatusAndPaymentDeadlineBefore(SettlementStatus.APPROVED, LocalDate.now());
        expired.forEach(s -> {
            s.setStatus(SettlementStatus.EXPIRED);
            notifService.sendToUser(s.getSettlementOfficer().getUserId(),
                "Settlement " + s.getProposalId() + " EXPIRED.", NotifCategory.SETTLEMENT, "settlements");
        });
        repo.saveAll(expired);
        log.info("Settlement expiry: {} expired", expired.size());
    }
}