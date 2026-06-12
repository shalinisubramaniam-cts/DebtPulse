package com.debtpulse.repository;
import com.debtpulse.entity.LegalCase;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface LegalCaseRepository extends JpaRepository<LegalCase, String> {
    List<LegalCase> findByAccount_AccountId(String accountId);
}