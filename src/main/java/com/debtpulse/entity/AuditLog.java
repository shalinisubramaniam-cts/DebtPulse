package com.debtpulse.entity;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.time.LocalDateTime;
@Entity @Table(name = "audit_log")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
public class AuditLog {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String auditId;
    @ManyToOne @JoinColumn(name = "user_id") private User performedBy;
    private String action;
    private String entityType;
    private String recordId;
    private String oldValue;
    private String newValue;
    @CreatedDate private LocalDateTime timestamp;
}