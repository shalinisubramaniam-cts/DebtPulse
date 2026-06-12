package com.debtpulse.entity;
import com.debtpulse.enums.CaseStatus;
import com.debtpulse.enums.CaseType;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
@Entity @Table(name = "legal_case")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class LegalCase {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String caseId;
    @ManyToOne @JoinColumn(name = "account_id") private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "officer_id") private User legalOfficer;
    @Enumerated(EnumType.STRING) private CaseType caseType;
    private LocalDate filingDate;
    private String courtName;
    private String caseNumber;
    @Enumerated(EnumType.STRING) @Builder.Default private CaseStatus status = CaseStatus.FILED;
}