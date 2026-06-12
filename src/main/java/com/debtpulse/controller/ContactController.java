package com.debtpulse.controller;
import com.debtpulse.dto.request.ContactAttemptRequest;
import com.debtpulse.entity.ContactAttempt;
import com.debtpulse.exception.ResourceNotFoundException;
import com.debtpulse.repository.*;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.List;
@RestController
@RequestMapping("/api/contacts")
public class ContactController {
    private final ContactAttemptRepository repo;
    private final DelinquentAccountRepository accountRepo;
    private final UserRepository userRepo;
    public ContactController(ContactAttemptRepository r, DelinquentAccountRepository a, UserRepository u) { repo=r; accountRepo=a; userRepo=u; }
    @PostMapping
    public ResponseEntity<ContactAttempt> log(@Valid @RequestBody ContactAttemptRequest req, Authentication auth) {
        var acc = accountRepo.findById(req.accountId()).orElseThrow(() -> new ResourceNotFoundException("Account not found"));
        var agent = userRepo.findById(auth.getName()).orElseThrow();
        var ca = ContactAttempt.builder().account(acc).agent(agent).attemptDate(req.attemptDate() != null ? req.attemptDate() : LocalDate.now()).channel(req.channel()).outcome(req.outcome()).notes(req.notes()).build();
        return ResponseEntity.status(201).body(repo.save(ca));
    }
    @GetMapping
    public ResponseEntity<List<ContactAttempt>> list(@RequestParam String accountId) {
        return ResponseEntity.ok(repo.findByAccount_AccountId(accountId));
    }
}