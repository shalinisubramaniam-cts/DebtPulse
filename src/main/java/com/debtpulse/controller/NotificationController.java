package com.debtpulse.controller;
import com.debtpulse.entity.Notification;
import com.debtpulse.repository.NotificationRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;
@RestController
@RequestMapping("/api/notifications")
public class NotificationController {
    private final NotificationRepository repo;
    public NotificationController(NotificationRepository r) { repo = r; }
    @GetMapping
    public ResponseEntity<List<Notification>> myNotifs(Authentication auth) {
        return ResponseEntity.ok(repo.findByUser_UserIdOrderByCreatedAtDesc(auth.getName()));
    }
    @GetMapping("/unread-count")
    public ResponseEntity<Map<String,Long>> unreadCount(Authentication auth) {
        return ResponseEntity.ok(Map.of("count", repo.countByUser_UserIdAndStatus(auth.getName(), "UNREAD")));
    }
    @PatchMapping("/{id}/read")
    public ResponseEntity<Void> markRead(@PathVariable String id) {
        repo.findById(id).ifPresent(n -> { n.setStatus("READ"); repo.save(n); });
        return ResponseEntity.ok().build();
    }
    @PatchMapping("/mark-all-read")
    public ResponseEntity<Void> markAllRead(Authentication auth) {
        var all = repo.findByUser_UserIdOrderByCreatedAtDesc(auth.getName());
        all.forEach(n -> n.setStatus("READ")); repo.saveAll(all);
        return ResponseEntity.ok().build();
    }
}