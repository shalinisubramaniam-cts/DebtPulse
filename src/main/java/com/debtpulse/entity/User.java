package com.debtpulse.entity;
import com.debtpulse.enums.Role;
import com.debtpulse.enums.UserStatus;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.time.LocalDateTime;
@Entity @Table(name = "users")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
@JsonIgnoreProperties({"hibernateLazyInitializer","handler"})
public class User {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String userId;
    private String fullName;
    @Column(unique = true) private String email;
    @JsonIgnore private String passwordHash;
    @Enumerated(EnumType.STRING) private Role role;
    private String branchId;
    @Enumerated(EnumType.STRING)
    @Builder.Default private UserStatus status = UserStatus.ACTIVE;
    @CreatedDate private LocalDateTime createdAt;
}