package com.debtpulse.scheduler;
import com.debtpulse.enums.NotifCategory;
import com.debtpulse.enums.PtpStatus;
import com.debtpulse.enums.VisitStatus;
import com.debtpulse.repository.FieldVisitRepository;
import com.debtpulse.repository.PtpRepository;
import com.debtpulse.service.NotificationService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
@Component
public class PtpBreachScheduler {
    private static final Logger log = LoggerFactory.getLogger(PtpBreachScheduler.class);
    private final PtpRepository ptpRepo;
    private final NotificationService notifService;
    private final FieldVisitRepository visitRepo;
    public PtpBreachScheduler(PtpRepository p, NotificationService n, FieldVisitRepository v) {
        ptpRepo=p; notifService=n; visitRepo=v;
    }
    @Scheduled(cron = "0 0 8 * * ?")
    @Transactional
    public void markBreachedPtps() {
        var breached = ptpRepo.findByStatusAndCommitmentDateBefore(PtpStatus.ACTIVE, LocalDate.now());
        breached.forEach(ptp -> {
            ptp.setStatus(PtpStatus.BROKEN);
            notifService.sendToUser(ptp.getAgent().getUserId(),
                "PTP " + ptp.getPtpId() + " BROKEN", NotifCategory.PTP, "ptp");
        });
        ptpRepo.saveAll(breached);
        log.info("PTP breach: {} marked BROKEN", breached.size());
    }
}