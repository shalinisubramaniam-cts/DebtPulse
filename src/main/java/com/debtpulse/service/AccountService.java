package com.debtpulse.service;
import com.debtpulse.entity.DelinquentAccount;
import com.debtpulse.enums.DpdBucket;
import com.debtpulse.repository.DelinquentAccountRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
@Service
public class AccountService {
    private final DelinquentAccountRepository repo;
    public AccountService(DelinquentAccountRepository repo) { this.repo = repo; }
    public DpdBucket classifyBucket(int dpd) {
        if (dpd <= 0) return null;
        if (dpd <= 30) return DpdBucket.X30;
        if (dpd <= 60) return DpdBucket.X60;
        if (dpd <= 90) return DpdBucket.X90;
        if (dpd <= 120) return DpdBucket.X120;
        if (dpd <= 180) return DpdBucket.X180;
        if (dpd <= 300) return DpdBucket.NPA;
        return DpdBucket.WRITE_OFF;
    }
    @Transactional
    public DelinquentAccount importAccount(DelinquentAccount account) {
        account.setBucket(classifyBucket(account.getDpd()));
        return repo.save(account);
    }
}