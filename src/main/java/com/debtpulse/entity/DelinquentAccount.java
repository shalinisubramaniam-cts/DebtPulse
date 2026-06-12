package com.debtpulse.entity;
import com.debtpulse.enums.AccountStatus;
import com.debtpulse.enums.DpdBucket;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.*;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.math.BigDecimal;
import java.time.LocalDateTime;
@Entity @Table(name = "delinquent_account")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
@JsonIgnoreProperties({"hibernateLazyInitializer", "handler"})
public class DelinquentAccount {
    @jakarta.persistence.Id @GeneratedValue(strategy = GenerationType.UUID)
    private String accountId;
    @Column(unique = true) private String loanRef;
    private String borrowerName;
    private String phone;
    private String address;
    private BigDecimal principalAmount;
    private BigDecimal totalOverdue;
    private Integer dpd;
    @Enumerated(EnumType.STRING) private DpdBucket bucket;
    @Enumerated(EnumType.STRING)
    @Builder.Default private AccountStatus status = AccountStatus.ACTIVE;
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "assigned_agent_id")
    @JsonIgnoreProperties({"hibernateLazyInitializer","handler","passwordHash","createdAt"})
    private User assignedAgent;
    @CreatedDate private LocalDateTime createdAt;
    @LastModifiedDate private LocalDateTime updatedAt;
}