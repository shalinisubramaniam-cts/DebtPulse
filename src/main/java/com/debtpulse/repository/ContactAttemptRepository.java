package com.debtpulse.repository;
import com.debtpulse.entity.ContactAttempt;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface ContactAttemptRepository extends JpaRepository<ContactAttempt, String> {
    List<ContactAttempt> findByAccount_AccountId(String accountId);
}