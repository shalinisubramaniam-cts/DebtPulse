# =====================================================
# DebtPulse Script 2 of 4 — Entities + Security Config
# Run from: C:\Users\2507306\projects\debtpulse-backend
# =====================================================
Write-Host ""
Write-Host "DebtPulse Auto-Setup — Script 2 of 4" -ForegroundColor Cyan
Write-Host "Creating entities and config..." -ForegroundColor Yellow
$BASE = "src/main/java/com/debtpulse"


Set-Content -Path "$BASE/entity/User.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.Role;
import com.debtpulse.enums.UserStatus;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.time.LocalDateTime;

@Entity @Table(name = "users")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
public class User {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String userId;
    private String fullName;
    @Column(unique = true) private String email;
    private String passwordHash;
    @Enumerated(EnumType.STRING) private Role role;
    private String branchId;
    @Enumerated(EnumType.STRING)
    @Builder.Default private UserStatus status = UserStatus.ACTIVE;
    @CreatedDate private LocalDateTime createdAt;
}
'@
Write-Host "  Created: User.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/DelinquentAccount.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.AccountStatus;
import com.debtpulse.enums.DpdBucket;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.*;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity @Table(name = "delinquent_account")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
public class DelinquentAccount {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String accountId;
    @Column(unique = true) private String loanRef;
    private String borrowerName;
    private String phone;
    private String address;
    private BigDecimal principalAmount;
    private BigDecimal totalOverdue;
    private Integer dpd;
    @Enumerated(EnumType.STRING) private DpdBucket bucket;
    @Enumerated(EnumType.STRING)
    @Builder.Default private AccountStatus status = AccountStatus.ACTIVE;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "assigned_agent_id")
    private User assignedAgent;
    @CreatedDate private LocalDateTime createdAt;
    @LastModifiedDate private LocalDateTime updatedAt;
}
'@
Write-Host "  Created: DelinquentAccount.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/CollateralAsset.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.VerificationStatus;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Entity @Table(name = "collateral_asset")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class CollateralAsset {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String assetId;
    @ManyToOne @JoinColumn(name = "account_id")
    private DelinquentAccount account;
    private String assetType;
    private String description;
    private BigDecimal estimatedValue;
    @Enumerated(EnumType.STRING)
    @Builder.Default private VerificationStatus verificationStatus = VerificationStatus.UNVERIFIED;
    private LocalDate lastVerifiedDate;
}
'@
Write-Host "  Created: CollateralAsset.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/BorrowerContact.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import jakarta.persistence.*;
import lombok.*;

@Entity @Table(name = "borrower_contact")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class BorrowerContact {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String contactId;
    @ManyToOne @JoinColumn(name = "account_id")
    private DelinquentAccount account;
    private String contactType;
    private String name;
    private String phone;
    private String relationship;
    @Builder.Default private String status = "ACTIVE";
}
'@
Write-Host "  Created: BorrowerContact.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/ContactAttempt.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.ContactChannel;
import com.debtpulse.enums.ContactOutcome;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;

@Entity @Table(name = "contact_attempt")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class ContactAttempt {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String attemptId;
    @ManyToOne @JoinColumn(name = "account_id")
    private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "agent_id")
    private User agent;
    private LocalDate attemptDate;
    @Enumerated(EnumType.STRING) private ContactChannel channel;
    @Enumerated(EnumType.STRING) private ContactOutcome outcome;
    @Column(length = 1000) private String notes;
}
'@
Write-Host "  Created: ContactAttempt.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/PromiseToPay.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.PtpStatus;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Entity @Table(name = "promise_to_pay")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class PromiseToPay {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String ptpId;
    @ManyToOne @JoinColumn(name = "account_id")
    private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "agent_id")
    private User agent;
    private LocalDate ptpDate;
    private BigDecimal ptpAmount;
    private LocalDate commitmentDate;
    @Builder.Default private BigDecimal actualPaid = BigDecimal.ZERO;
    @Enumerated(EnumType.STRING)
    @Builder.Default private PtpStatus status = PtpStatus.ACTIVE;
}
'@
Write-Host "  Created: PromiseToPay.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/FieldVisit.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.VisitStatus;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;

@Entity @Table(name = "field_visit")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class FieldVisit {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String visitId;
    @ManyToOne @JoinColumn(name = "account_id")
    private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "officer_id")
    private User officer;
    private LocalDate scheduledDate;
    private LocalDate visitDate;
    @Builder.Default private Boolean borrowerMet = false;
    @Builder.Default private Boolean assetSighted = false;
    @Column(length = 2000) private String outcome;
    private String nextAction;
    @Enumerated(EnumType.STRING)
    @Builder.Default private VisitStatus status = VisitStatus.SCHEDULED;
}
'@
Write-Host "  Created: FieldVisit.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/AssetVerificationReport.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.AssetCondition;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Entity @Table(name = "asset_verification_report")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class AssetVerificationReport {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String reportId;
    @ManyToOne @JoinColumn(name = "visit_id")
    private FieldVisit visit;
    @ManyToOne @JoinColumn(name = "asset_id")
    private CollateralAsset asset;
    @Enumerated(EnumType.STRING) private AssetCondition condition;
    private String currentLocation;
    private BigDecimal realisableValue;
    @Column(length = 1000) private String remarks;
    @ManyToOne @JoinColumn(name = "verified_by")
    private User verifiedBy;
    private LocalDate verificationDate;
}
'@
Write-Host "  Created: AssetVerificationReport.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/SettlementProposal.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.*;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity @Table(name = "settlement_proposal")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
public class SettlementProposal {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String proposalId;
    @ManyToOne @JoinColumn(name = "account_id")
    private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "officer_id")
    private User settlementOfficer;
    private BigDecimal outstandingAmount;
    private BigDecimal settlementAmount;
    private BigDecimal haircutPercent;
    private LocalDate paymentDeadline;
    @Enumerated(EnumType.STRING) private ApprovalLevel requiredLevel;
    @Enumerated(EnumType.STRING) private ApprovalLevel currentStep;
    @Enumerated(EnumType.STRING)
    @Builder.Default private SettlementStatus status = SettlementStatus.PENDING_APPROVAL;
    @Column(length = 1000) private String notes;
    @CreatedDate private LocalDateTime createdAt;
    @OneToMany(mappedBy = "settlement", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("level ASC")
    @Builder.Default private List<ApprovalStep> approvalSteps = new ArrayList<>();
}
'@
Write-Host "  Created: SettlementProposal.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/ApprovalStep.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.ApprovalDecision;
import com.debtpulse.enums.ApprovalLevel;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity @Table(name = "approval_step")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class ApprovalStep {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String stepId;
    @ManyToOne @JoinColumn(name = "settlement_id")
    private SettlementProposal settlement;
    @Enumerated(EnumType.STRING) private ApprovalLevel level;
    @ManyToOne @JoinColumn(name = "approver_id")
    private User approver;
    @Enumerated(EnumType.STRING)
    @Builder.Default private ApprovalDecision decision = ApprovalDecision.PENDING;
    @Column(length = 1000) private String remarks;
    private LocalDateTime decidedAt;
}
'@
Write-Host "  Created: ApprovalStep.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/RestructuringProposal.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.RestructuringStatus;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Entity @Table(name = "restructuring_proposal")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class RestructuringProposal {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String proposalId;
    @ManyToOne @JoinColumn(name = "account_id")
    private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "officer_id")
    private User officer;
    private Integer revisedTenureMonths;
    private BigDecimal revisedEmi;
    private BigDecimal waiverAmount;
    private LocalDate startDate;
    @Enumerated(EnumType.STRING)
    @Builder.Default private RestructuringStatus status = RestructuringStatus.DRAFT;
}
'@
Write-Host "  Created: RestructuringProposal.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/LegalCase.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.CaseStatus;
import com.debtpulse.enums.CaseType;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;

@Entity @Table(name = "legal_case")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class LegalCase {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String caseId;
    @ManyToOne @JoinColumn(name = "account_id")
    private DelinquentAccount account;
    @ManyToOne @JoinColumn(name = "officer_id")
    private User legalOfficer;
    @Enumerated(EnumType.STRING) private CaseType caseType;
    private LocalDate filingDate;
    private String courtName;
    private String caseNumber;
    @Enumerated(EnumType.STRING)
    @Builder.Default private CaseStatus status = CaseStatus.FILED;
}
'@
Write-Host "  Created: LegalCase.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/CourtHearing.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.HearingOutcome;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;

@Entity @Table(name = "court_hearing")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class CourtHearing {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String hearingId;
    @ManyToOne @JoinColumn(name = "case_id")
    private LegalCase legalCase;
    private LocalDate hearingDate;
    @Enumerated(EnumType.STRING) private HearingOutcome outcome;
    private LocalDate nextHearingDate;
    @Column(length = 1000) private String notes;
}
'@
Write-Host "  Created: CourtHearing.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/RecoveryOrder.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.OrderStatus;
import com.debtpulse.enums.OrderType;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;

@Entity @Table(name = "recovery_order")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class RecoveryOrder {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String orderId;
    @ManyToOne @JoinColumn(name = "case_id")
    private LegalCase legalCase;
    @Enumerated(EnumType.STRING) private OrderType orderType;
    private LocalDate issuedDate;
    private LocalDate executionDeadline;
    @Enumerated(EnumType.STRING)
    @Builder.Default private OrderStatus status = OrderStatus.ISSUED;
}
'@
Write-Host "  Created: RecoveryOrder.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/Notification.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import com.debtpulse.enums.NotifCategory;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.time.LocalDateTime;

@Entity @Table(name = "notification")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
public class Notification {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String notifId;
    @ManyToOne @JoinColumn(name = "user_id")
    private User user;
    @Column(length = 2000) private String message;
    @Enumerated(EnumType.STRING) private NotifCategory category;
    @Builder.Default private String status = "UNREAD";
    private String link;
    @CreatedDate private LocalDateTime createdAt;
}
'@
Write-Host "  Created: Notification.java" -ForegroundColor Green

Set-Content -Path "$BASE/entity/AuditLog.java" -Encoding UTF8 -Value @'
package com.debtpulse.entity;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.time.LocalDateTime;

@Entity @Table(name = "audit_log")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
@EntityListeners(AuditingEntityListener.class)
public class AuditLog {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private String auditId;
    @ManyToOne @JoinColumn(name = "user_id")
    private User performedBy;
    private String action;
    private String entityType;
    private String recordId;
    private String oldValue;
    private String newValue;
    @CreatedDate private LocalDateTime timestamp;
}
'@
Write-Host "  Created: AuditLog.java" -ForegroundColor Green

Set-Content -Path "$BASE/config/AuditConfig.java" -Encoding UTF8 -Value @'
package com.debtpulse.config;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

@Configuration
@EnableJpaAuditing
public class AuditConfig {}
'@
Write-Host "  Created: AuditConfig.java" -ForegroundColor Green

Set-Content -Path "$BASE/config/JwtTokenProvider.java" -Encoding UTF8 -Value @'
package com.debtpulse.config;
import com.debtpulse.entity.User;
import io.jsonwebtoken.*;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import javax.crypto.SecretKey;
import java.util.Date;

@Component
public class JwtTokenProvider {
    @Value("${jwt.secret}") private String secret;
    @Value("${jwt.expiry-ms}") private long expiry;

    public String generateToken(User user) {
        return Jwts.builder()
            .subject(user.getUserId())
            .claim("role", user.getRole().name())
            .claim("branchId", user.getBranchId())
            .claim("name", user.getFullName())
            .issuedAt(new Date())
            .expiration(new Date(System.currentTimeMillis() + expiry))
            .signWith(getKey())
            .compact();
    }

    public Claims extractClaims(String token) {
        return Jwts.parser().verifyWith(getKey()).build()
            .parseSignedClaims(token).getPayload();
    }

    public boolean isValid(String token) {
        try { extractClaims(token); return true; }
        catch (JwtException e) { return false; }
    }

    private SecretKey getKey() {
        return Keys.hmacShaKeyFor(Decoders.BASE64.decode(secret));
    }
}
'@
Write-Host "  Created: JwtTokenProvider.java" -ForegroundColor Green

Set-Content -Path "$BASE/config/JwtAuthFilter.java" -Encoding UTF8 -Value @'
package com.debtpulse.config;
import io.jsonwebtoken.Claims;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import java.io.IOException;
import java.util.List;

@Component
public class JwtAuthFilter extends OncePerRequestFilter {
    private final JwtTokenProvider jwt;
    public JwtAuthFilter(JwtTokenProvider jwt) { this.jwt = jwt; }

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res,
                                    FilterChain chain) throws ServletException, IOException {
        String header = req.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            String token = header.substring(7);
            if (jwt.isValid(token)) {
                Claims c = jwt.extractClaims(token);
                var auth = new UsernamePasswordAuthenticationToken(
                    c.getSubject(), null,
                    List.of(new SimpleGrantedAuthority("ROLE_" + c.get("role"))));
                SecurityContextHolder.getContext().setAuthentication(auth);
            }
        }
        chain.doFilter(req, res);
    }
}
'@
Write-Host "  Created: JwtAuthFilter.java" -ForegroundColor Green

Set-Content -Path "$BASE/config/SecurityConfig.java" -Encoding UTF8 -Value @'
package com.debtpulse.config;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration @EnableWebSecurity @EnableMethodSecurity
public class SecurityConfig {
    private final JwtAuthFilter jwtFilter;
    public SecurityConfig(JwtAuthFilter jwtFilter) { this.jwtFilter = jwtFilter; }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        return http
            .csrf(AbstractHttpConfigurer::disable)
            .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/api/auth/**", "/swagger-ui/**",
                    "/swagger-ui.html", "/v3/api-docs/**", "/actuator/health").permitAll()
                .requestMatchers("/api/settlements/*/decide")
                    .hasAnyRole("L1_APPROVER","L2_APPROVER","L3_APPROVER")
                .requestMatchers("/api/admin/**").hasRole("ADMIN")
                .requestMatchers("/api/analytics/**","/api/reports/**")
                    .hasAnyRole("PORTFOLIO_MANAGER","ADMIN")
                .anyRequest().authenticated()
            )
            .addFilterBefore(jwtFilter, UsernamePasswordAuthenticationFilter.class)
            .build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() { return new BCryptPasswordEncoder(); }
}
'@
Write-Host "  Created: SecurityConfig.java" -ForegroundColor Green

Write-Host ""
Write-Host "Script 2 DONE — 16 entities + 4 config files created." -ForegroundColor Cyan
Write-Host "Now run: 3_services.ps1" -ForegroundColor Yellow
