package com.debtpulse.scheduler;
import com.debtpulse.repository.DelinquentAccountRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
@Component
public class DpdBucketScheduler {
    private static final Logger log = LoggerFactory.getLogger(DpdBucketScheduler.class);
    private final DelinquentAccountRepository repo;
    public DpdBucketScheduler(DelinquentAccountRepository repo) { this.repo = repo; }
    @Scheduled(cron = "0 30 0 * * ?")
    @Transactional
    public void incrementDpd() {
        int updated = repo.incrementDpdForActiveAccounts();
        log.info("DPD scheduler: incremented {} accounts", updated);
    }
}