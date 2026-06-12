package com.debtpulse.entity;
import com.debtpulse.enums.*;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
@Entity @Table(name = "settlement_proposal")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
@JsonIgnoreProperties({"hibernateLazyInitializer","handler"})
public class SettlementProposal {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String proposalId;
    @ManyToOne @JoinColumn(name = "account_id") private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "officer_id") private User settlementOfficer;
    private BigDecimal outstandingAmount;
    private BigDecimal settlementAmount;
    private BigDecimal haircutPercent;
    private LocalDate paymentDeadline;
    @Enumerated(EnumType.STRING) private ApprovalLevel requiredLevel;
    @Enumerated(EnumType.STRING) private ApprovalLevel currentStep;
    @Enumerated(EnumType.STRING)
    @Builder.Default private SettlementStatus status = SettlementStatus.PENDING_APPROVAL;
    @Column(length = 1000) private String notes;
    @CreatedDate private LocalDateTime createdAt;
    @OneToMany(mappedBy = "settlement", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("level ASC")
    @Builder.Default private List<ApprovalStep> approvalSteps = new ArrayList<>();
}