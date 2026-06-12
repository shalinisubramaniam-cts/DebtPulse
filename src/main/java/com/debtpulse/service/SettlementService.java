package com.debtpulse.service;
import com.debtpulse.dto.request.SettlementRequest;
import com.debtpulse.entity.*;
import com.debtpulse.enums.*;
import com.debtpulse.exception.*;
import com.debtpulse.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.List;
@Service
public class SettlementService {
    private final SettlementProposalRepository settlementRepo;
    private final DelinquentAccountRepository accountRepo;
    private final UserRepository userRepo;
    private final NotificationService notifService;
    private final AuditService auditService;
    public SettlementService(SettlementProposalRepository s, DelinquentAccountRepository a, UserRepository u, NotificationService n, AuditService au) {
        settlementRepo=s; accountRepo=a; userRepo=u; notifService=n; auditService=au;
    }
    @Transactional
    public SettlementProposal submit(SettlementRequest req, String officerId) {
        BigDecimal haircut = req.outstanding().subtract(req.settlementAmount()).divide(req.outstanding(), 4, RoundingMode.HALF_UP).multiply(BigDecimal.valueOf(100)).setScale(2, RoundingMode.HALF_UP);
        List<ApprovalLevel> required = requiredLevels(haircut);
        SettlementProposal proposal = SettlementProposal.builder()
            .account(accountRepo.findById(req.accountId()).orElseThrow(() -> new ResourceNotFoundException("Account not found")))
            .settlementOfficer(userRepo.findById(officerId).orElseThrow())
            .outstandingAmount(req.outstanding()).settlementAmount(req.settlementAmount())
            .haircutPercent(haircut).paymentDeadline(req.deadline())
            .requiredLevel(required.get(required.size()-1)).currentStep(ApprovalLevel.L1).notes(req.notes()).build();
        for (ApprovalLevel lvl : ApprovalLevel.values()) {
            userRepo.findFirstByRole(roleFor(lvl)).ifPresent(approver ->
                proposal.getApprovalSteps().add(ApprovalStep.builder().settlement(proposal).level(lvl).approver(approver).decision(required.contains(lvl) ? ApprovalDecision.PENDING : ApprovalDecision.SKIPPED).build()));
        }
        settlementRepo.save(proposal);
        notifService.notifyApprover(ApprovalLevel.L1, proposal, "ACTION REQUIRED");
        auditService.log("CREATE", "SettlementProposal", proposal.getProposalId(), officerId);
        return proposal;
    }
    @Transactional
    public void decide(String proposalId, ApprovalLevel level, ApprovalDecision decision, String remarks, String approverId) {
        SettlementProposal s = settlementRepo.findById(proposalId).orElseThrow(() -> new ResourceNotFoundException("Proposal not found"));
        if (s.getCurrentStep() != level) throw new UnauthorizedActionException("Level " + level + " is not active");
        ApprovalStep step = s.getApprovalSteps().stream().filter(st -> st.getLevel() == level).findFirst().orElseThrow(() -> new BusinessRuleException("Step not found", "STEP_NOT_FOUND"));
        step.setDecision(decision); step.setRemarks(remarks); step.setDecidedAt(LocalDateTime.now());
        auditService.log(decision.name(), "SettlementProposal", proposalId, approverId);
        if (decision == ApprovalDecision.REJECTED) {
            s.setStatus(SettlementStatus.REJECTED); s.setCurrentStep(null);
            notifService.sendToUser(s.getSettlementOfficer().getUserId(), "Settlement " + proposalId + " REJECTED at " + level, NotifCategory.SETTLEMENT, "settlements");
        } else {
            List<ApprovalLevel> required = requiredLevels(s.getHaircutPercent());
            int idx = required.indexOf(level);
            if (idx < required.size()-1) {
                ApprovalLevel next = required.get(idx+1); s.setCurrentStep(next);
                notifService.notifyApprover(next, s, "ACTION REQUIRED - approved by " + level);
            } else {
                s.setStatus(SettlementStatus.APPROVED); s.setCurrentStep(null);
                notifService.sendToUser(s.getSettlementOfficer().getUserId(), "Settlement " + proposalId + " FULLY APPROVED", NotifCategory.SETTLEMENT, "settlements");
                userRepo.findFirstByRole(Role.PORTFOLIO_MANAGER).ifPresent(pm -> notifService.sendToUser(pm.getUserId(), "Settlement " + proposalId + " approved. Haircut: " + s.getHaircutPercent() + "%", NotifCategory.PORTFOLIO, "analytics"));
            }
        }
        settlementRepo.save(s);
    }
    public List<ApprovalLevel> requiredLevels(BigDecimal haircut) {
        if (haircut.compareTo(BigDecimal.TEN) < 0) return List.of(ApprovalLevel.L1);
        if (haircut.compareTo(BigDecimal.valueOf(25)) < 0) return List.of(ApprovalLevel.L1, ApprovalLevel.L2);
        return List.of(ApprovalLevel.L1, ApprovalLevel.L2, ApprovalLevel.L3);
    }
    private Role roleFor(ApprovalLevel lvl) {
        return switch(lvl) { case L1 -> Role.L1_APPROVER; case L2 -> Role.L2_APPROVER; case L3 -> Role.L3_APPROVER; };
    }
}