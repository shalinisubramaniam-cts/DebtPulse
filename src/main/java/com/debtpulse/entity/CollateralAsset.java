package com.debtpulse.entity;
import com.debtpulse.enums.VerificationStatus;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
@Entity @Table(name = "collateral_asset")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class CollateralAsset {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String assetId;
    @ManyToOne @JoinColumn(name = "account_id") private DelinquentAccount account;
    private String assetType;
    private String description;
    private BigDecimal estimatedValue;
    @Enumerated(EnumType.STRING) @Builder.Default private VerificationStatus verificationStatus = VerificationStatus.UNVERIFIED;
    private LocalDate lastVerifiedDate;
}