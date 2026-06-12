package com.debtpulse.entity;
import com.debtpulse.enums.VisitStatus;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
@Entity @Table(name = "field_visit")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class FieldVisit {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String visitId;
    @ManyToOne @JoinColumn(name = "account_id") private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "officer_id") private User officer;
    private LocalDate scheduledDate;
    private LocalDate visitDate;
    @Builder.Default private Boolean borrowerMet = false;
    @Builder.Default private Boolean assetSighted = false;
    @Column(length = 2000) private String outcome;
    private String nextAction;
    @Enumerated(EnumType.STRING)
    @Builder.Default private VisitStatus status = VisitStatus.SCHEDULED;
}