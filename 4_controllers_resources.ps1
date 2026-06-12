# =====================================================
# DebtPulse Script 4 of 4 - Controllers + DTOs + Resources
# =====================================================
Write-Host ""
Write-Host "DebtPulse Auto-Setup - Script 4 of 4" -ForegroundColor Cyan
$p = (Get-Location).Path

function W($rel, $txt) {
    $full = Join-Path $p $rel.Replace('/', '\')
    $dir  = Split-Path $full
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($full, $txt, [System.Text.Encoding]::UTF8)
    Write-Host ("  OK: " + (Split-Path $rel -Leaf)) -ForegroundColor Green
}

$b = "src/main/java/com/debtpulse"
$r = "src/main/resources"

Write-Host "DTOs..." -ForegroundColor Yellow

W "$b/dto/request/LoginRequest.java" @"
package com.debtpulse.dto.request;
import jakarta.validation.constraints.*;
public record LoginRequest(@NotBlank @Email String email, @NotBlank String password) {}
"@

W "$b/dto/request/SettlementRequest.java" @"
package com.debtpulse.dto.request;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;
public record SettlementRequest(
    @NotBlank String accountId,
    @NotNull @Positive BigDecimal outstanding,
    @NotNull @Positive BigDecimal settlementAmount,
    @NotNull LocalDate deadline,
    String notes
) {}
"@

W "$b/dto/request/ApprovalDecisionRequest.java" @"
package com.debtpulse.dto.request;
import com.debtpulse.enums.ApprovalDecision;
import jakarta.validation.constraints.NotNull;
public record ApprovalDecisionRequest(@NotNull ApprovalDecision decision, String remarks) {}
"@

W "$b/dto/request/PtpRequest.java" @"
package com.debtpulse.dto.request;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;
public record PtpRequest(
    @NotBlank String accountId,
    @NotNull @Positive BigDecimal ptpAmount,
    @NotNull LocalDate commitmentDate
) {}
"@

W "$b/dto/request/ContactAttemptRequest.java" @"
package com.debtpulse.dto.request;
import com.debtpulse.enums.ContactChannel;
import com.debtpulse.enums.ContactOutcome;
import jakarta.validation.constraints.*;
import java.time.LocalDate;
public record ContactAttemptRequest(
    @NotBlank String accountId,
    @NotNull ContactChannel channel,
    @NotNull ContactOutcome outcome,
    LocalDate attemptDate,
    String notes
) {}
"@

Write-Host "Controllers..." -ForegroundColor Yellow

W "$b/controller/AuthController.java" @"
package com.debtpulse.controller;
import com.debtpulse.dto.request.LoginRequest;
import com.debtpulse.service.AuthService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.Map;
@RestController
@RequestMapping("/api/auth")
@Tag(name = "Authentication")
public class AuthController {
    private final AuthService authService;
    public AuthController(AuthService a) { authService = a; }
    @PostMapping("/login")
    public ResponseEntity<Map<String,String>> login(@Valid @RequestBody LoginRequest req) {
        return ResponseEntity.ok(authService.login(req.email(), req.password()));
    }
}
"@

W "$b/controller/AccountController.java" @"
package com.debtpulse.controller;
import com.debtpulse.entity.DelinquentAccount;
import com.debtpulse.enums.AccountStatus;
import com.debtpulse.enums.DpdBucket;
import com.debtpulse.exception.ResourceNotFoundException;
import com.debtpulse.repository.DelinquentAccountRepository;
import com.debtpulse.service.AccountService;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController
@RequestMapping("/api/accounts")
@Tag(name = "Loan Portfolio")
public class AccountController {
    private final DelinquentAccountRepository repo;
    private final AccountService accountService;
    public AccountController(DelinquentAccountRepository r, AccountService a) {
        repo=r; accountService=a;
    }
    @GetMapping
    public ResponseEntity<List<DelinquentAccount>> list(
            @RequestParam(required=false) DpdBucket bucket,
            @RequestParam(required=false) AccountStatus status) {
        if (bucket != null) return ResponseEntity.ok(repo.findByBucket(bucket));
        if (status != null) return ResponseEntity.ok(repo.findByStatus(status));
        return ResponseEntity.ok(repo.findAll());
    }
    @GetMapping("/{id}")
    public ResponseEntity<DelinquentAccount> getById(@PathVariable String id) {
        return ResponseEntity.ok(repo.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Account not found: " + id)));
    }
    @PostMapping("/import")
    public ResponseEntity<DelinquentAccount> importAcc(@RequestBody DelinquentAccount account) {
        return ResponseEntity.status(201).body(accountService.importAccount(account));
    }
}
"@

W "$b/controller/SettlementController.java" @"
package com.debtpulse.controller;
import com.debtpulse.dto.request.ApprovalDecisionRequest;
import com.debtpulse.dto.request.SettlementRequest;
import com.debtpulse.entity.SettlementProposal;
import com.debtpulse.enums.ApprovalLevel;
import com.debtpulse.enums.SettlementStatus;
import com.debtpulse.exception.ResourceNotFoundException;
import com.debtpulse.repository.SettlementProposalRepository;
import com.debtpulse.service.SettlementService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController
@RequestMapping("/api/settlements")
@Tag(name = "Settlement and Approval Chain")
public class SettlementController {
    private final SettlementService service;
    private final SettlementProposalRepository repo;
    public SettlementController(SettlementService s, SettlementProposalRepository r) {
        service=s; repo=r;
    }
    @PostMapping
    public ResponseEntity<SettlementProposal> submit(
            @Valid @RequestBody SettlementRequest req, Authentication auth) {
        return ResponseEntity.status(201).body(service.submit(req, auth.getName()));
    }
    @GetMapping
    public ResponseEntity<List<SettlementProposal>> list(
            @RequestParam(required=false) SettlementStatus status) {
        return ResponseEntity.ok(status != null ? repo.findByStatus(status) : repo.findAll());
    }
    @GetMapping("/{id}")
    public ResponseEntity<SettlementProposal> getById(@PathVariable String id) {
        return ResponseEntity.ok(repo.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Not found: " + id)));
    }
    @GetMapping("/approval-queue")
    public ResponseEntity<List<SettlementProposal>> myQueue(Authentication auth) {
        return ResponseEntity.ok(repo.findPendingForApprover(auth.getName()));
    }
    @PostMapping("/{id}/decide")
    public ResponseEntity<Void> decide(
            @PathVariable String id, @RequestParam ApprovalLevel level,
            @Valid @RequestBody ApprovalDecisionRequest req, Authentication auth) {
        service.decide(id, level, req.decision(), req.remarks(), auth.getName());
        return ResponseEntity.ok().build();
    }
    @PatchMapping("/{id}/mark-paid")
    public ResponseEntity<Void> markPaid(@PathVariable String id) {
        var s = repo.findById(id).orElseThrow();
        s.setStatus(SettlementStatus.PAID);
        repo.save(s);
        return ResponseEntity.ok().build();
    }
}
"@

W "$b/controller/NotificationController.java" @"
package com.debtpulse.controller;
import com.debtpulse.entity.Notification;
import com.debtpulse.repository.NotificationRepository;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;
@RestController
@RequestMapping("/api/notifications")
@Tag(name = "Notifications")
public class NotificationController {
    private final NotificationRepository repo;
    public NotificationController(NotificationRepository r) { repo = r; }
    @GetMapping
    public ResponseEntity<List<Notification>> myNotifs(Authentication auth) {
        return ResponseEntity.ok(repo.findByUser_UserIdOrderByCreatedAtDesc(auth.getName()));
    }
    @GetMapping("/unread-count")
    public ResponseEntity<Map<String,Long>> unreadCount(Authentication auth) {
        return ResponseEntity.ok(Map.of("count",
            repo.countByUser_UserIdAndStatus(auth.getName(), "UNREAD")));
    }
    @PatchMapping("/{id}/read")
    public ResponseEntity<Void> markRead(@PathVariable String id) {
        repo.findById(id).ifPresent(n -> { n.setStatus("READ"); repo.save(n); });
        return ResponseEntity.ok().build();
    }
    @PatchMapping("/mark-all-read")
    public ResponseEntity<Void> markAllRead(Authentication auth) {
        var all = repo.findByUser_UserIdOrderByCreatedAtDesc(auth.getName());
        all.forEach(n -> n.setStatus("READ"));
        repo.saveAll(all);
        return ResponseEntity.ok().build();
    }
}
"@

W "$b/controller/ContactController.java" @"
package com.debtpulse.controller;
import com.debtpulse.dto.request.ContactAttemptRequest;
import com.debtpulse.entity.ContactAttempt;
import com.debtpulse.exception.ResourceNotFoundException;
import com.debtpulse.repository.*;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.List;
@RestController
@RequestMapping("/api/contacts")
@Tag(name = "Contact and Follow-Up")
public class ContactController {
    private final ContactAttemptRepository repo;
    private final DelinquentAccountRepository accountRepo;
    private final UserRepository userRepo;
    public ContactController(ContactAttemptRepository r, DelinquentAccountRepository a, UserRepository u) {
        repo=r; accountRepo=a; userRepo=u;
    }
    @PostMapping
    public ResponseEntity<ContactAttempt> log(
            @Valid @RequestBody ContactAttemptRequest req, Authentication auth) {
        var acc = accountRepo.findById(req.accountId())
            .orElseThrow(() -> new ResourceNotFoundException("Account not found"));
        var agent = userRepo.findById(auth.getName()).orElseThrow();
        var ca = ContactAttempt.builder()
            .account(acc).agent(agent)
            .attemptDate(req.attemptDate() != null ? req.attemptDate() : LocalDate.now())
            .channel(req.channel()).outcome(req.outcome()).notes(req.notes())
            .build();
        return ResponseEntity.status(201).body(repo.save(ca));
    }
    @GetMapping
    public ResponseEntity<List<ContactAttempt>> list(@RequestParam String accountId) {
        return ResponseEntity.ok(repo.findByAccount_AccountId(accountId));
    }
}
"@

Write-Host "application.properties..." -ForegroundColor Yellow
W "$r/application.properties" @"
spring.application.name=debtpulse
server.port=8080
spring.datasource.url=jdbc:mysql://localhost:3306/debtpulse_db?useSSL=false&serverTimezone=Asia/Kolkata&allowPublicKeyRetrieval=true
spring.datasource.username=debtpulse_user
spring.datasource.password=Dp@2024Secure!
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.show-sql=false
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.MySQL8Dialect
spring.jpa.open-in-view=false
spring.flyway.enabled=true
spring.flyway.locations=classpath:db/migration
spring.flyway.baseline-on-migrate=true
jwt.secret=404E635266556A586E3272357538782F413F4428472B4B6250645367566B5970
jwt.expiry-ms=86400000
spring.task.scheduling.pool.size=5
management.endpoints.web.exposure.include=health,info,metrics
springdoc.swagger-ui.path=/swagger-ui.html
springdoc.api-docs.path=/v3/api-docs
logging.level.com.debtpulse=DEBUG
logging.level.org.springframework.security=WARN
"@

Write-Host "Flyway SQL migrations..." -ForegroundColor Yellow
W "$r/db/migration/V1__create_tables.sql" @"
CREATE TABLE users (
    user_id VARCHAR(36) PRIMARY KEY, full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL, password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(30) NOT NULL, branch_id VARCHAR(20) NOT NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE', created_at DATETIME(6)
);
CREATE TABLE delinquent_account (
    account_id VARCHAR(36) PRIMARY KEY, loan_ref VARCHAR(50) UNIQUE NOT NULL,
    borrower_name VARCHAR(100) NOT NULL, phone VARCHAR(20), address VARCHAR(500),
    principal_amount DECIMAL(15,2) NOT NULL, total_overdue DECIMAL(15,2) NOT NULL,
    dpd INT DEFAULT 0, bucket VARCHAR(20), status VARCHAR(20) DEFAULT 'ACTIVE',
    assigned_agent_id VARCHAR(36), created_at DATETIME(6), updated_at DATETIME(6),
    FOREIGN KEY (assigned_agent_id) REFERENCES users(user_id)
);
CREATE TABLE collateral_asset (
    asset_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    asset_type VARCHAR(50), description VARCHAR(500), estimated_value DECIMAL(15,2),
    verification_status VARCHAR(30) DEFAULT 'UNVERIFIED', last_verified_date DATE,
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id)
);
CREATE TABLE borrower_contact (
    contact_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    contact_type VARCHAR(30), name VARCHAR(100), phone VARCHAR(20),
    relationship VARCHAR(50), status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id)
);
CREATE TABLE contact_attempt (
    attempt_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    agent_id VARCHAR(36) NOT NULL, attempt_date DATE, channel VARCHAR(20),
    outcome VARCHAR(30), notes VARCHAR(1000),
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (agent_id) REFERENCES users(user_id)
);
CREATE TABLE promise_to_pay (
    ptp_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    agent_id VARCHAR(36) NOT NULL, ptp_date DATE, ptp_amount DECIMAL(15,2) NOT NULL,
    commitment_date DATE NOT NULL, actual_paid DECIMAL(15,2) DEFAULT 0.00,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (agent_id) REFERENCES users(user_id)
);
CREATE TABLE field_visit (
    visit_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    officer_id VARCHAR(36) NOT NULL, scheduled_date DATE, visit_date DATE,
    borrower_met TINYINT(1) DEFAULT 0, asset_sighted TINYINT(1) DEFAULT 0,
    outcome VARCHAR(2000), next_action VARCHAR(500), status VARCHAR(30) DEFAULT 'SCHEDULED',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (officer_id) REFERENCES users(user_id)
);
CREATE TABLE asset_verification_report (
    report_id VARCHAR(36) PRIMARY KEY, visit_id VARCHAR(36) NOT NULL,
    asset_id VARCHAR(36) NOT NULL, condition VARCHAR(20), current_location VARCHAR(500),
    realisable_value DECIMAL(15,2), remarks VARCHAR(1000), verified_by VARCHAR(36),
    verification_date DATE,
    FOREIGN KEY (visit_id) REFERENCES field_visit(visit_id),
    FOREIGN KEY (asset_id) REFERENCES collateral_asset(asset_id),
    FOREIGN KEY (verified_by) REFERENCES users(user_id)
);
CREATE TABLE settlement_proposal (
    proposal_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    officer_id VARCHAR(36) NOT NULL, outstanding_amount DECIMAL(15,2) NOT NULL,
    settlement_amount DECIMAL(15,2) NOT NULL, haircut_percent DECIMAL(6,2),
    payment_deadline DATE NOT NULL, required_level VARCHAR(5), current_step VARCHAR(5),
    status VARCHAR(30) DEFAULT 'PENDING_APPROVAL', notes VARCHAR(1000), created_at DATETIME(6),
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (officer_id) REFERENCES users(user_id)
);
CREATE TABLE approval_step (
    step_id VARCHAR(36) PRIMARY KEY, settlement_id VARCHAR(36) NOT NULL,
    level VARCHAR(5) NOT NULL, approver_id VARCHAR(36),
    decision VARCHAR(20) DEFAULT 'PENDING', remarks VARCHAR(1000), decided_at DATETIME(6),
    FOREIGN KEY (settlement_id) REFERENCES settlement_proposal(proposal_id),
    FOREIGN KEY (approver_id) REFERENCES users(user_id)
);
CREATE TABLE restructuring_proposal (
    proposal_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    officer_id VARCHAR(36) NOT NULL, revised_tenure_months INT,
    revised_emi DECIMAL(12,2), waiver_amount DECIMAL(12,2), start_date DATE,
    status VARCHAR(30) DEFAULT 'DRAFT',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (officer_id) REFERENCES users(user_id)
);
CREATE TABLE legal_case (
    case_id VARCHAR(36) PRIMARY KEY, account_id VARCHAR(36) NOT NULL,
    officer_id VARCHAR(36) NOT NULL, case_type VARCHAR(40), filing_date DATE,
    court_name VARCHAR(200), case_number VARCHAR(100), status VARCHAR(30) DEFAULT 'FILED',
    FOREIGN KEY (account_id) REFERENCES delinquent_account(account_id),
    FOREIGN KEY (officer_id) REFERENCES users(user_id)
);
CREATE TABLE court_hearing (
    hearing_id VARCHAR(36) PRIMARY KEY, case_id VARCHAR(36) NOT NULL,
    hearing_date DATE, outcome VARCHAR(30), next_hearing_date DATE, notes VARCHAR(1000),
    FOREIGN KEY (case_id) REFERENCES legal_case(case_id)
);
CREATE TABLE recovery_order (
    order_id VARCHAR(36) PRIMARY KEY, case_id VARCHAR(36) NOT NULL,
    order_type VARCHAR(30), issued_date DATE, execution_deadline DATE,
    status VARCHAR(30) DEFAULT 'ISSUED',
    FOREIGN KEY (case_id) REFERENCES legal_case(case_id)
);
CREATE TABLE notification (
    notif_id VARCHAR(36) PRIMARY KEY, user_id VARCHAR(36) NOT NULL,
    message VARCHAR(2000), category VARCHAR(30), status VARCHAR(20) DEFAULT 'UNREAD',
    link VARCHAR(200), created_at DATETIME(6),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
CREATE TABLE audit_log (
    audit_id VARCHAR(36) PRIMARY KEY, user_id VARCHAR(36), action VARCHAR(50) NOT NULL,
    entity_type VARCHAR(60), record_id VARCHAR(36), old_value VARCHAR(200),
    new_value VARCHAR(200), timestamp DATETIME(6),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
"@

W "$r/db/migration/V2__triggers.sql" @"
CREATE TRIGGER trg_classify_bucket_insert
BEFORE INSERT ON delinquent_account FOR EACH ROW
BEGIN
  SET NEW.bucket = CASE
    WHEN NEW.dpd BETWEEN 1 AND 30 THEN 'X30'
    WHEN NEW.dpd BETWEEN 31 AND 60 THEN 'X60'
    WHEN NEW.dpd BETWEEN 61 AND 90 THEN 'X90'
    WHEN NEW.dpd BETWEEN 91 AND 120 THEN 'X120'
    WHEN NEW.dpd BETWEEN 121 AND 180 THEN 'X180'
    WHEN NEW.dpd BETWEEN 181 AND 300 THEN 'NPA'
    WHEN NEW.dpd > 300 THEN 'WRITE_OFF'
    ELSE 'X30' END;
END;
//
CREATE TRIGGER trg_classify_bucket_update
BEFORE UPDATE ON delinquent_account FOR EACH ROW
BEGIN
  SET NEW.bucket = CASE
    WHEN NEW.dpd BETWEEN 1 AND 30 THEN 'X30'
    WHEN NEW.dpd BETWEEN 31 AND 60 THEN 'X60'
    WHEN NEW.dpd BETWEEN 61 AND 90 THEN 'X90'
    WHEN NEW.dpd BETWEEN 91 AND 120 THEN 'X120'
    WHEN NEW.dpd BETWEEN 121 AND 180 THEN 'X180'
    WHEN NEW.dpd BETWEEN 181 AND 300 THEN 'NPA'
    WHEN NEW.dpd > 300 THEN 'WRITE_OFF'
    ELSE NEW.bucket END;
END;
//
CREATE TRIGGER trg_settlement_validate
BEFORE INSERT ON settlement_proposal FOR EACH ROW
BEGIN
  IF NEW.settlement_amount >= NEW.outstanding_amount THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Settlement amount must be less than outstanding amount';
  END IF;
  SET NEW.haircut_percent = ROUND(
    (NEW.outstanding_amount - NEW.settlement_amount) / NEW.outstanding_amount * 100, 2);
END;
//
CREATE TRIGGER trg_account_to_legal
AFTER INSERT ON legal_case FOR EACH ROW
BEGIN
  UPDATE delinquent_account SET status = 'LEGAL', updated_at = NOW()
  WHERE account_id = NEW.account_id AND status = 'ACTIVE';
END;
//
CREATE TRIGGER trg_account_settled
AFTER UPDATE ON settlement_proposal FOR EACH ROW
BEGIN
  IF NEW.status = 'PAID' AND OLD.status != 'PAID' THEN
    UPDATE delinquent_account SET status = 'SETTLED', updated_at = NOW()
    WHERE account_id = NEW.account_id;
  END IF;
END;
//
CREATE TRIGGER trg_account_closed
AFTER UPDATE ON recovery_order FOR EACH ROW
BEGIN
  IF NEW.status = 'EXECUTED' AND OLD.status != 'EXECUTED' THEN
    UPDATE delinquent_account da
    INNER JOIN legal_case lc ON lc.account_id = da.account_id
    SET da.status = 'CLOSED', da.updated_at = NOW()
    WHERE lc.case_id = NEW.case_id;
  END IF;
END;
//
"@

W "$r/db/migration/V3__seed_data.sql" @"
INSERT INTO users (user_id,full_name,email,password_hash,role,branch_id,status) VALUES
('U01','Arjun Sharma','agent@dp.com','`$2a`$10`$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','COLLECTIONS_AGENT','B01','ACTIVE'),
('U02','Priya Nair','field@dp.com','`$2a`$10`$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','FIELD_OFFICER','B01','ACTIVE'),
('U03','Vikram Reddy','legal@dp.com','`$2a`$10`$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','LEGAL_OFFICER','B01','ACTIVE'),
('U04','Kavitha Menon','so@dp.com','`$2a`$10`$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','SETTLEMENT_OFFICER','B01','ACTIVE'),
('U05','Suresh Babu','l1@dp.com','`$2a`$10`$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','L1_APPROVER','B01','ACTIVE'),
('U06','Rekha Iyer','l2@dp.com','`$2a`$10`$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','L2_APPROVER','B01','ACTIVE'),
('U07','Dinesh Kumar','l3@dp.com','`$2a`$10`$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','L3_APPROVER','B01','ACTIVE'),
('U08','Rajesh Kumar','pm@dp.com','`$2a`$10`$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','PORTFOLIO_MANAGER','B01','ACTIVE'),
('U09','Sunita Patel','admin@dp.com','`$2a`$10`$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LPVyc0MZFZa','ADMIN','B01','ACTIVE');
INSERT INTO delinquent_account (account_id,loan_ref,borrower_name,phone,address,principal_amount,total_overdue,dpd,status,assigned_agent_id) VALUES
('A01','LN-2024-1001','Mohan Das','9876543210','14 MG Road Chennai',450000,67500,35,'ACTIVE','U01'),
('A02','LN-2024-1002','Sunita Rao','9876543211','22 Anna Nagar Chennai',280000,56000,72,'ACTIVE','U01'),
('A03','LN-2024-1003','Ramesh Iyer','9876543212','7 Besant Nagar Chennai',650000,195000,95,'ACTIVE','U01'),
('A04','LN-2024-1004','Lakshmi Devi','9876543213','3 T Nagar Chennai',180000,72000,128,'ACTIVE','U01'),
('A05','LN-2024-1005','Karthik Balan','9876543214','55 Adyar Chennai',920000,460000,185,'ACTIVE','U01');
INSERT INTO settlement_proposal (proposal_id,account_id,officer_id,outstanding_amount,settlement_amount,payment_deadline,required_level,current_step,status,notes) VALUES
('SP01','A03','U04',195000,140000,'2024-07-15','L3','L1','PENDING_APPROVAL','Borrower agreed. Gold asset verified.');
INSERT INTO approval_step (step_id,settlement_id,level,approver_id,decision) VALUES
('AS01','SP01','L1','U05','PENDING'),
('AS02','SP01','L2','U06','PENDING'),
('AS03','SP01','L3','U07','PENDING');
INSERT INTO notification (notif_id,user_id,message,category,status,link) VALUES
(UUID(),'U05','ACTION REQUIRED: Settlement SP01 awaits your L1 approval.','SETTLEMENT','UNREAD','approval-queue'),
(UUID(),'U06','UPCOMING: Settlement SP01 needs your L2 approval after L1.','SETTLEMENT','UNREAD','approval-queue'),
(UUID(),'U07','UPCOMING: Settlement SP01 needs your L3 final approval.','SETTLEMENT','UNREAD','approval-queue');
"@

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " ALL SCRIPTS COMPLETE! 60+ files created." -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Now in STS:" -ForegroundColor Yellow
Write-Host "1. Right-click project > Refresh" -ForegroundColor White
Write-Host "2. Right-click pom.xml > Maven > Update Project > Force Update > OK" -ForegroundColor White
Write-Host "3. Right-click project > Run As > Spring Boot App" -ForegroundColor White
Write-Host "4. Browser: http://localhost:8080/swagger-ui.html" -ForegroundColor White
