package com.debtpulse.controller;
import com.debtpulse.dto.request.CreateUserRequest;
import com.debtpulse.entity.User;
import com.debtpulse.enums.UserStatus;
import com.debtpulse.repository.UserRepository;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;
@RestController
@RequestMapping("/api/users")
public class UserController {
    private final UserRepository repo;
    private final PasswordEncoder encoder;
    public UserController(UserRepository r, PasswordEncoder e) { repo=r; encoder=e; }
    @GetMapping
    public ResponseEntity<List<User>> list() {
        return ResponseEntity.ok(repo.findAll());
    }
    @PostMapping
    public ResponseEntity<User> create(@Valid @RequestBody CreateUserRequest req) {
        if (repo.findByEmail(req.email()).isPresent())
            return ResponseEntity.badRequest().build();
        User user = User.builder()
            .fullName(req.fullName())
            .email(req.email())
            .passwordHash(encoder.encode(req.password()))
            .role(req.role())
            .branchId(req.branchId() != null ? req.branchId() : "B01")
            .status(UserStatus.ACTIVE)
            .build();
        return ResponseEntity.status(201).body(repo.save(user));
    }
    @PatchMapping("/{id}/status")
    public ResponseEntity<Void> updateStatus(@PathVariable String id, @RequestParam UserStatus status) {
        repo.findById(id).ifPresent(u -> { u.setStatus(status); repo.save(u); });
        return ResponseEntity.ok().build();
    }
    @GetMapping("/{id}")
    public ResponseEntity<User> getById(@PathVariable String id) {
        return repo.findById(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }
}