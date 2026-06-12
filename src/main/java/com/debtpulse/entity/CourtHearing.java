package com.debtpulse.entity;
import com.debtpulse.enums.HearingOutcome;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
@Entity @Table(name = "court_hearing")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class CourtHearing {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String hearingId;
    @ManyToOne @JoinColumn(name = "case_id") private LegalCase legalCase;
    private LocalDate hearingDate;
    @Enumerated(EnumType.STRING) private HearingOutcome outcome;
    private LocalDate nextHearingDate;
    @Column(length = 1000) private String notes;
}