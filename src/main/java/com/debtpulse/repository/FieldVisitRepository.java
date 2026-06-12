package com.debtpulse.repository;
import com.debtpulse.entity.FieldVisit;
import com.debtpulse.enums.VisitStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface FieldVisitRepository extends JpaRepository<FieldVisit, String> {
    List<FieldVisit> findByOfficer_UserId(String officerId);
    List<FieldVisit> findByAccount_AccountId(String accountId);
    long countByAccount_AccountIdAndStatus(String accountId, VisitStatus status);
    boolean existsByAccount_AccountIdAndStatus(String accountId, VisitStatus status);
}