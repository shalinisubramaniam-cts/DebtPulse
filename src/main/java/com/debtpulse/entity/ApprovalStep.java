package com.debtpulse.entity;
import com.debtpulse.enums.ApprovalDecision;
import com.debtpulse.enums.ApprovalLevel;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;
@Entity @Table(name = "approval_step")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class ApprovalStep {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String stepId;
    @ManyToOne @JoinColumn(name = "settlement_id")
    @JsonIgnore
    private SettlementProposal settlement;
    @Enumerated(EnumType.STRING) private ApprovalLevel level;
    @ManyToOne @JoinColumn(name = "approver_id") private User approver;
    @Enumerated(EnumType.STRING) @Builder.Default private ApprovalDecision decision = ApprovalDecision.PENDING;
    @Column(length = 1000) private String remarks;
    private LocalDateTime decidedAt;
}