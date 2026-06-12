package com.debtpulse.entity;
import com.debtpulse.enums.RestructuringStatus;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
@Entity @Table(name = "restructuring_proposal")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class RestructuringProposal {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String proposalId;
    @ManyToOne @JoinColumn(name = "account_id") private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "officer_id") private User officer;
    private Integer revisedTenureMonths;
    private BigDecimal revisedEmi;
    private BigDecimal waiverAmount;
    private LocalDate startDate;
    @Enumerated(EnumType.STRING) @Builder.Default private RestructuringStatus status = RestructuringStatus.DRAFT;
}