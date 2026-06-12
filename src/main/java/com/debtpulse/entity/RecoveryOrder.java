package com.debtpulse.entity;
import com.debtpulse.enums.OrderStatus;
import com.debtpulse.enums.OrderType;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
@Entity @Table(name = "recovery_order")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class RecoveryOrder {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String orderId;
    @ManyToOne @JoinColumn(name = "case_id") private LegalCase legalCase;
    @Enumerated(EnumType.STRING) private OrderType orderType;
    private LocalDate issuedDate;
    private LocalDate executionDeadline;
    @Enumerated(EnumType.STRING) @Builder.Default private OrderStatus status = OrderStatus.ISSUED;
}