package com.debtpulse.repository;
import com.debtpulse.entity.CourtHearing;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface CourtHearingRepository extends JpaRepository<CourtHearing, String> {
    List<CourtHearing> findByLegalCase_CaseId(String caseId);
}