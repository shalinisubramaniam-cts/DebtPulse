package com.debtpulse.entity;
import com.debtpulse.enums.ContactChannel;
import com.debtpulse.enums.ContactOutcome;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
@Entity @Table(name = "contact_attempt")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class ContactAttempt {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String attemptId;
    @ManyToOne @JoinColumn(name = "account_id") private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "agent_id") private User agent;
    private LocalDate attemptDate;
    @Enumerated(EnumType.STRING) private ContactChannel channel;
    @Enumerated(EnumType.STRING) private ContactOutcome outcome;
    @Column(length = 1000) private String notes;
}