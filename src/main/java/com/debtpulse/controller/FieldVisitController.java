package com.debtpulse.controller;
import com.debtpulse.dto.request.FieldVisitRequest;
import com.debtpulse.entity.FieldVisit;
import com.debtpulse.enums.NotifCategory;
import com.debtpulse.enums.VisitStatus;
import com.debtpulse.exception.ResourceNotFoundException;
import com.debtpulse.repository.DelinquentAccountRepository;
import com.debtpulse.repository.FieldVisitRepository;
import com.debtpulse.repository.UserRepository;
import com.debtpulse.service.NotificationService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.List;
@RestController
@RequestMapping("/api/visits")
public class FieldVisitController {
    private final FieldVisitRepository visitRepo;
    private final DelinquentAccountRepository accountRepo;
    private final UserRepository userRepo;
    private final NotificationService notifService;
    public FieldVisitController(FieldVisitRepository v, DelinquentAccountRepository a,
                                UserRepository u, NotificationService n) {
        visitRepo=v; accountRepo=a; userRepo=u; notifService=n;
    }
    @PostMapping
    public ResponseEntity<FieldVisit> schedule(@Valid @RequestBody FieldVisitRequest req,
                                               Authentication auth) {
        var account = accountRepo.findById(req.accountId())
            .orElseThrow(() -> new ResourceNotFoundException("Account not found: " + req.accountId()));
        var officer = userRepo.findById(auth.getName()).orElseThrow();
        var visit = FieldVisit.builder()
            .account(account)
            .officer(officer)
            .scheduledDate(req.scheduledDate())
            .borrowerMet(false)
            .assetSighted(false)
            .status(VisitStatus.SCHEDULED)
            .build();
        var saved = visitRepo.save(visit);
        notifService.sendToUser(auth.getName(),
            "Field visit scheduled for " + account.getBorrowerName() +
            " on " + req.scheduledDate(),
            NotifCategory.FIELD_VISIT, "visits");
        return ResponseEntity.status(201).body(saved);
    }
    @GetMapping
    public ResponseEntity<List<FieldVisit>> list(@RequestParam String accountId) {
        return ResponseEntity.ok(visitRepo.findByAccount_AccountId(accountId));
    }
    @GetMapping("/my-visits")
    public ResponseEntity<List<FieldVisit>> myVisits(Authentication auth) {
        return ResponseEntity.ok(visitRepo.findByOfficer_UserId(auth.getName()));
    }
    @PatchMapping("/{id}/complete")
    public ResponseEntity<Void> complete(@PathVariable String id,
            @RequestParam Boolean borrowerMet,
            @RequestParam Boolean assetSighted,
            @RequestParam String outcome,
            @RequestParam(required=false) String nextAction) {
        visitRepo.findById(id).ifPresent(v -> {
            v.setBorrowerMet(borrowerMet);
            v.setAssetSighted(assetSighted);
            v.setOutcome(outcome);
            v.setNextAction(nextAction);
            v.setVisitDate(LocalDate.now());
            v.setStatus(VisitStatus.COMPLETED);
            visitRepo.save(v);
            notifService.sendToUser(v.getOfficer().getUserId(),
                "Visit completed for " + v.getAccount().getBorrowerName(),
                NotifCategory.FIELD_VISIT, "visits");
        });
        return ResponseEntity.ok().build();
    }
    @PatchMapping("/{id}/missed")
    public ResponseEntity<Void> markMissed(@PathVariable String id) {
        visitRepo.findById(id).ifPresent(v -> {
            v.setStatus(VisitStatus.MISSED);
            visitRepo.save(v);
        });
        return ResponseEntity.ok().build();
    }
}