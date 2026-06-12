package com.debtpulse.repository;
import com.debtpulse.entity.SettlementProposal;
import com.debtpulse.enums.SettlementStatus;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
public interface SettlementProposalRepository extends JpaRepository<SettlementProposal, String> {
    @Query("SELECT DISTINCT s FROM SettlementProposal s LEFT JOIN FETCH s.approvalSteps WHERE s.status = :status")
    List<SettlementProposal> findByStatus(@Param("status") SettlementStatus status);
    @Query("SELECT DISTINCT s FROM SettlementProposal s LEFT JOIN FETCH s.approvalSteps")
    List<SettlementProposal> findAllWithSteps();
    @Query("SELECT DISTINCT s FROM SettlementProposal s LEFT JOIN FETCH s.approvalSteps WHERE s.proposalId = :id")
    Optional<SettlementProposal> findByIdWithSteps(@Param("id") String id);
    List<SettlementProposal> findByStatusAndPaymentDeadlineBefore(SettlementStatus status, LocalDate date);
    @Query("SELECT DISTINCT s FROM SettlementProposal s JOIN FETCH s.approvalSteps st WHERE st.approver.userId = :approverId AND st.decision = com.debtpulse.enums.ApprovalDecision.PENDING AND s.currentStep = st.level")
    List<SettlementProposal> findPendingForApprover(@Param("approverId") String approverId);
}