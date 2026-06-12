package com.debtpulse.entity;
import com.debtpulse.enums.NotifCategory;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.time.LocalDateTime;
@Entity @Table(name = "notification")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
public class Notification {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String notifId;
    @ManyToOne @JoinColumn(name = "user_id") private User user;
    @Column(length = 2000) private String message;
    @Enumerated(EnumType.STRING) private NotifCategory category;
    @Builder.Default private String status = "UNREAD";
    private String link;
    @CreatedDate private LocalDateTime createdAt;
}