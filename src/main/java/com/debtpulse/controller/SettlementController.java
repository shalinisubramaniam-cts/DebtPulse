package com.debtpulse.controller;
import com.debtpulse.dto.request.ApprovalDecisionRequest;
import com.debtpulse.dto.request.SettlementRequest;
import com.debtpulse.entity.ApprovalStep;
import com.debtpulse.entity.SettlementProposal;
import com.debtpulse.enums.ApprovalLevel;
import com.debtpulse.enums.SettlementStatus;
import com.debtpulse.exception.ResourceNotFoundException;
import com.debtpulse.repository.SettlementProposalRepository;
import com.debtpulse.service.SettlementService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.*;
@RestController
@RequestMapping("/api/settlements")
public class SettlementController {
    private final SettlementService service;
    private final SettlementProposalRepository repo;
    public SettlementController(SettlementService s, SettlementProposalRepository r) { service=s; repo=r; }
    private Map<String,Object> toDto(SettlementProposal s) {
        Map<String,Object> m = new LinkedHashMap<>();
        m.put("proposalId", s.getProposalId());
        m.put("accountId", s.getAccount().getAccountId());
        m.put("borrowerName", s.getAccount().getBorrowerName());
        m.put("officerName", s.getSettlementOfficer().getFullName());
        m.put("outstandingAmount", s.getOutstandingAmount());
        m.put("settlementAmount", s.getSettlementAmount());
        m.put("haircutPercent", s.getHaircutPercent());
        m.put("paymentDeadline", s.getPaymentDeadline());
        m.put("requiredLevel", s.getRequiredLevel());
        m.put("currentStep", s.getCurrentStep());
        m.put("status", s.getStatus());
        m.put("notes", s.getNotes());
        m.put("createdAt", s.getCreatedAt());
        List<Map<String,Object>> steps = new ArrayList<>();
        for (ApprovalStep st : s.getApprovalSteps()) {
            Map<String,Object> sm = new LinkedHashMap<>();
            sm.put("stepId", st.getStepId());
            sm.put("level", st.getLevel());
            sm.put("approver", st.getApprover() != null ? st.getApprover().getFullName() : null);
            sm.put("decision", st.getDecision());
            sm.put("remarks", st.getRemarks());
            sm.put("decidedAt", st.getDecidedAt());
            steps.add(sm);
        }
        m.put("approvalSteps", steps);
        return m;
    }
    @PostMapping
    public ResponseEntity<Map<String,Object>> submit(@Valid @RequestBody SettlementRequest req, Authentication auth) {
        SettlementProposal saved = service.submit(req, auth.getName());
        return ResponseEntity.status(201).body(toDto(repo.findByIdWithSteps(saved.getProposalId()).orElse(saved)));
    }
    @GetMapping
    public ResponseEntity<List<Map<String,Object>>> list(@RequestParam(required=false) SettlementStatus status) {
        List<SettlementProposal> list = status != null ? repo.findByStatus(status) : repo.findAllWithSteps();
        return ResponseEntity.ok(list.stream().map(this::toDto).toList());
    }
    @GetMapping("/{id}")
    public ResponseEntity<Map<String,Object>> getById(@PathVariable String id) {
        return ResponseEntity.ok(toDto(repo.findByIdWithSteps(id)
            .orElseThrow(() -> new ResourceNotFoundException("Not found: " + id))));
    }
    @GetMapping("/approval-queue")
    public ResponseEntity<List<Map<String,Object>>> myQueue(Authentication auth) {
        return ResponseEntity.ok(repo.findPendingForApprover(auth.getName()).stream().map(this::toDto).toList());
    }
    @PostMapping("/{id}/decide")
    public ResponseEntity<Void> decide(@PathVariable String id, @RequestParam ApprovalLevel level,
            @Valid @RequestBody ApprovalDecisionRequest req, Authentication auth) {
        service.decide(id, level, req.decision(), req.remarks(), auth.getName());
        return ResponseEntity.ok().build();
    }
    @PatchMapping("/{id}/mark-paid")
    public ResponseEntity<Void> markPaid(@PathVariable String id) {
        SettlementProposal s = repo.findById(id).orElseThrow();
        s.setStatus(SettlementStatus.PAID);
        repo.save(s);
        return ResponseEntity.ok().build();
    }
}