package com.debtpulse.controller;
import com.debtpulse.entity.DelinquentAccount;
import com.debtpulse.enums.AccountStatus;
import com.debtpulse.enums.DpdBucket;
import com.debtpulse.exception.ResourceNotFoundException;
import com.debtpulse.repository.DelinquentAccountRepository;
import com.debtpulse.service.AccountService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController
@RequestMapping("/api/accounts")
public class AccountController {
    private final DelinquentAccountRepository repo;
    private final AccountService accountService;
    public AccountController(DelinquentAccountRepository r, AccountService a) { repo=r; accountService=a; }
    @GetMapping
    public ResponseEntity<List<DelinquentAccount>> list(
            @RequestParam(required=false) DpdBucket bucket,
            @RequestParam(required=false) AccountStatus status) {
        if (bucket != null) return ResponseEntity.ok(repo.findByBucket(bucket));
        if (status != null) return ResponseEntity.ok(repo.findByStatus(status));
        return ResponseEntity.ok(repo.findAll());
    }
    @GetMapping("/{id}")
    public ResponseEntity<DelinquentAccount> getById(@PathVariable String id) {
        return ResponseEntity.ok(repo.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Account not found: " + id)));
    }
    @PostMapping("/import")
    public ResponseEntity<DelinquentAccount> importAcc(@RequestBody DelinquentAccount account) {
        return ResponseEntity.status(201).body(accountService.importAccount(account));
    }
}