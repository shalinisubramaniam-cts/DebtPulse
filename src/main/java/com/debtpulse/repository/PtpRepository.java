package com.debtpulse.repository;
import com.debtpulse.entity.PromiseToPay;
import com.debtpulse.enums.PtpStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;
public interface PtpRepository extends JpaRepository<PromiseToPay, String> {
    List<PromiseToPay> findByAccount_AccountId(String accountId);
    List<PromiseToPay> findByStatusAndCommitmentDateBefore(PtpStatus status, LocalDate date);
    long countByAccount_AccountIdAndStatus(String accountId, PtpStatus status);
}