package com.debtpulse.repository;
import com.debtpulse.entity.DelinquentAccount;
import com.debtpulse.enums.AccountStatus;
import com.debtpulse.enums.DpdBucket;
import org.springframework.data.jpa.repository.*;
import java.util.List;
public interface DelinquentAccountRepository extends JpaRepository<DelinquentAccount, String> {
    List<DelinquentAccount> findByAssignedAgent_UserId(String agentId);
    List<DelinquentAccount> findByBucket(DpdBucket bucket);
    List<DelinquentAccount> findByStatus(AccountStatus status);
    @Modifying
    @Query("UPDATE DelinquentAccount a SET a.dpd = a.dpd + 1 WHERE a.status = com.debtpulse.enums.AccountStatus.ACTIVE")
    int incrementDpdForActiveAccounts();
}