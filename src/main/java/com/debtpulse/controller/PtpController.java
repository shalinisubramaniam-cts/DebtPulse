package com.debtpulse.controller;
import com.debtpulse.dto.request.PtpRequest;
import com.debtpulse.entity.PromiseToPay;
import com.debtpulse.enums.NotifCategory;
import com.debtpulse.enums.PtpStatus;
import com.debtpulse.exception.ResourceNotFoundException;
import com.debtpulse.repository.DelinquentAccountRepository;
import com.debtpulse.repository.PtpRepository;
import com.debtpulse.repository.UserRepository;
import com.debtpulse.service.NotificationService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
@RestController
@RequestMapping("/api/ptps")
public class PtpController {
    private final PtpRepository ptpRepo;
    private final DelinquentAccountRepository accountRepo;
    private final UserRepository userRepo;
    private final NotificationService notifService;
    public PtpController(PtpRepository p, DelinquentAccountRepository a,
                         UserRepository u, NotificationService n) {
        ptpRepo=p; accountRepo=a; userRepo=u; notifService=n;
    }
    @PostMapping
    public ResponseEntity<PromiseToPay> create(@Valid @RequestBody PtpRequest req,
                                               Authentication auth) {
        var account = accountRepo.findById(req.accountId())
            .orElseThrow(() -> new ResourceNotFoundException("Account not found: " + req.accountId()));
        var agent = userRepo.findById(auth.getName()).orElseThrow();
        var ptp = PromiseToPay.builder()
            .account(account)
            .agent(agent)
            .ptpDate(LocalDate.now())
            .ptpAmount(req.ptpAmount())
            .commitmentDate(req.commitmentDate())
            .actualPaid(BigDecimal.ZERO)
            .status(PtpStatus.ACTIVE)
            .build();
        var saved = ptpRepo.save(ptp);
        notifService.sendToUser(auth.getName(),
            "PTP created for " + account.getBorrowerName() +
            " — Rs." + req.ptpAmount() + " by " + req.commitmentDate(),
            NotifCategory.PTP, "ptps");
        return ResponseEntity.status(201).body(saved);
    }
    @GetMapping
    public ResponseEntity<List<PromiseToPay>> list(@RequestParam String accountId) {
        return ResponseEntity.ok(ptpRepo.findByAccount_AccountId(accountId));
    }
    @GetMapping("/{id}")
    public ResponseEntity<PromiseToPay> getById(@PathVariable String id) {
        return ptpRepo.findById(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }
    @PatchMapping("/{id}/mark-kept")
    public ResponseEntity<Void> markKept(@PathVariable String id,
                                         @RequestParam BigDecimal amountPaid) {
        ptpRepo.findById(id).ifPresent(ptp -> {
            ptp.setActualPaid(amountPaid);
            ptp.setStatus(amountPaid.compareTo(ptp.getPtpAmount()) >= 0
                ? PtpStatus.KEPT : PtpStatus.PARTIAL);
            ptpRepo.save(ptp);
            notifService.sendToUser(ptp.getAgent().getUserId(),
                "PTP " + id + " marked " + ptp.getStatus(),
                NotifCategory.PTP, "ptps");
        });
        return ResponseEntity.ok().build();
    }
    @PatchMapping("/{id}/reschedule")
    public ResponseEntity<Void> reschedule(@PathVariable String id,
                                           @RequestParam LocalDate newDate) {
        ptpRepo.findById(id).ifPresent(ptp -> {
            ptp.setCommitmentDate(newDate);
            ptp.setStatus(PtpStatus.RESCHEDULED);
            ptpRepo.save(ptp);
        });
        return ResponseEntity.ok().build();
    }
}