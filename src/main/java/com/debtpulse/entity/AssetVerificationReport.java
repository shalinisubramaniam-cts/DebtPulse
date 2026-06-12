package com.debtpulse.entity;
import com.debtpulse.enums.AssetCondition;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
@Entity @Table(name = "asset_verification_report")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class AssetVerificationReport {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String reportId;
    @ManyToOne @JoinColumn(name = "visit_id") private FieldVisit visit;
    @ManyToOne @JoinColumn(name = "asset_id") private CollateralAsset asset;
    @Enumerated(EnumType.STRING) @Column(name = "asset_condition") private AssetCondition condition;
    private String currentLocation;
    private BigDecimal realisableValue;
    @Column(length = 1000) private String remarks;
    @ManyToOne @JoinColumn(name = "verified_by") private User verifiedBy;
    private LocalDate verificationDate;
}