package com.debtpulse.entity;
import com.debtpulse.enums.PtpStatus;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
@Entity @Table(name = "promise_to_pay")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class PromiseToPay {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String ptpId;
    @ManyToOne @JoinColumn(name = "account_id") private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "agent_id") private User agent;
    private LocalDate ptpDate;
    private BigDecimal ptpAmount;
    private LocalDate commitmentDate;
    @Builder.Default private BigDecimal actualPaid = BigDecimal.ZERO;
    @Enumerated(EnumType.STRING)
    @Builder.Default private PtpStatus status = PtpStatus.ACTIVE;
}