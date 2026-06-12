# =====================================================
# DebtPulse Script 3 of 4 - Repos + Services + Schedulers
# Rewritten to avoid ALL PowerShell escaping issues
# =====================================================
Write-Host ""
Write-Host "DebtPulse Auto-Setup - Script 3 of 4" -ForegroundColor Cyan
$p = (Get-Location).Path

function W($rel, $txt) {
    $full = Join-Path $p $rel.Replace('/', '\')
    $dir  = Split-Path $full
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($full, $txt, [System.Text.Encoding]::UTF8)
    Write-Host ("  OK: " + (Split-Path $rel -Leaf)) -ForegroundColor Green
}

$b = "src/main/java/com/debtpulse"

Write-Host "Repositories..." -ForegroundColor Yellow

W "$b/repository/UserRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.User;
import com.debtpulse.enums.Role;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
public interface UserRepository extends JpaRepository<User, String> {
    Optional<User> findByEmail(String email);
    Optional<User> findFirstByRole(Role role);
}
"@

W "$b/repository/DelinquentAccountRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.DelinquentAccount;
import com.debtpulse.enums.AccountStatus;
import com.debtpulse.enums.DpdBucket;
import org.springframework.data.jpa.repository.*;
import java.util.List;
public interface DelinquentAccountRepository extends JpaRepository<DelinquentAccount, String> {
    List<DelinquentAccount> findByAssignedAgent_UserId(String agentId);
    List<DelinquentAccount> findByBucket(DpdBucket bucket);
    List<DelinquentAccount> findByStatus(AccountStatus status);
    @Modifying
    @Query("UPDATE DelinquentAccount a SET a.dpd = a.dpd + 1 WHERE a.status = com.debtpulse.enums.AccountStatus.ACTIVE")
    int incrementDpdForActiveAccounts();
}
"@

W "$b/repository/PtpRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.PromiseToPay;
import com.debtpulse.enums.PtpStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;
public interface PtpRepository extends JpaRepository<PromiseToPay, String> {
    List<PromiseToPay> findByAccount_AccountId(String accountId);
    List<PromiseToPay> findByStatusAndCommitmentDateBefore(PtpStatus status, LocalDate date);
    long countByAccount_AccountIdAndStatus(String accountId, PtpStatus status);
}
"@

W "$b/repository/FieldVisitRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.FieldVisit;
import com.debtpulse.enums.VisitStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface FieldVisitRepository extends JpaRepository<FieldVisit, String> {
    List<FieldVisit> findByOfficer_UserId(String officerId);
    List<FieldVisit> findByAccount_AccountId(String accountId);
    long countByAccount_AccountIdAndStatus(String accountId, VisitStatus status);
    boolean existsByAccount_AccountIdAndStatus(String accountId, VisitStatus status);
}
"@

W "$b/repository/SettlementProposalRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.SettlementProposal;
import com.debtpulse.enums.SettlementStatus;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.util.List;
public interface SettlementProposalRepository extends JpaRepository<SettlementProposal, String> {
    List<SettlementProposal> findByStatus(SettlementStatus status);
    List<SettlementProposal> findByStatusAndPaymentDeadlineBefore(SettlementStatus status, LocalDate date);
    @Query("SELECT s FROM SettlementProposal s JOIN s.approvalSteps st WHERE st.approver.userId = :approverId AND st.decision = com.debtpulse.enums.ApprovalDecision.PENDING AND s.currentStep = st.level")
    List<SettlementProposal> findPendingForApprover(@Param("approverId") String approverId);
}
"@

W "$b/repository/LegalCaseRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.LegalCase;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface LegalCaseRepository extends JpaRepository<LegalCase, String> {
    List<LegalCase> findByAccount_AccountId(String accountId);
}
"@

W "$b/repository/NotificationRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.Notification;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface NotificationRepository extends JpaRepository<Notification, String> {
    List<Notification> findByUser_UserIdOrderByCreatedAtDesc(String userId);
    long countByUser_UserIdAndStatus(String userId, String status);
}
"@

W "$b/repository/AuditLogRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.AuditLog;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface AuditLogRepository extends JpaRepository<AuditLog, String> {
    List<AuditLog> findByEntityTypeOrderByTimestampDesc(String entityType);
}
"@

W "$b/repository/ContactAttemptRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.ContactAttempt;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface ContactAttemptRepository extends JpaRepository<ContactAttempt, String> {
    List<ContactAttempt> findByAccount_AccountId(String accountId);
}
"@

W "$b/repository/CourtHearingRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.CourtHearing;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface CourtHearingRepository extends JpaRepository<CourtHearing, String> {
    List<CourtHearing> findByCaseId(String caseId);
}
"@

W "$b/repository/RecoveryOrderRepository.java" @"
package com.debtpulse.repository;
import com.debtpulse.entity.RecoveryOrder;
import org.springframework.data.jpa.repository.JpaRepository;
public interface RecoveryOrderRepository extends JpaRepository<RecoveryOrder, String> {}
"@

Write-Host "Exceptions..." -ForegroundColor Yellow

W "$b/exception/ResourceNotFoundException.java" @"
package com.debtpulse.exception;
public class ResourceNotFoundException extends RuntimeException {
    public ResourceNotFoundException(String msg) { super(msg); }
}
"@

W "$b/exception/UnauthorizedActionException.java" @"
package com.debtpulse.exception;
public class UnauthorizedActionException extends RuntimeException {
    public UnauthorizedActionException(String msg) { super(msg); }
}
"@

W "$b/exception/BusinessRuleException.java" @"
package com.debtpulse.exception;
import lombok.Getter;
@Getter
public class BusinessRuleException extends RuntimeException {
    private final String ruleCode;
    public BusinessRuleException(String msg, String ruleCode) {
        super(msg); this.ruleCode = ruleCode;
    }
}
"@

W "$b/exception/GlobalExceptionHandler.java" @"
package com.debtpulse.exception;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;
import java.util.*;
@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<?> notFound(ResourceNotFoundException ex) {
        return ResponseEntity.status(404).body(Map.of("error", ex.getMessage()));
    }
    @ExceptionHandler(UnauthorizedActionException.class)
    public ResponseEntity<?> unauthorized(UnauthorizedActionException ex) {
        return ResponseEntity.status(403).body(Map.of("error", ex.getMessage()));
    }
    @ExceptionHandler(BusinessRuleException.class)
    public ResponseEntity<?> rule(BusinessRuleException ex) {
        return ResponseEntity.badRequest().body(
            Map.of("error", ex.getMessage(), "rule", ex.getRuleCode()));
    }
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<?> validation(MethodArgumentNotValidException ex) {
        Map<String,String> errors = new HashMap<>();
        ex.getBindingResult().getFieldErrors()
            .forEach(e -> errors.put(e.getField(), e.getDefaultMessage()));
        return ResponseEntity.badRequest().body(errors);
    }
}
"@

Write-Host "Services..." -ForegroundColor Yellow

W "$b/service/AuditService.java" @"
package com.debtpulse.service;
import com.debtpulse.entity.AuditLog;
import com.debtpulse.repository.AuditLogRepository;
import com.debtpulse.repository.UserRepository;
import org.springframework.stereotype.Service;
@Service
public class AuditService {
    private final AuditLogRepository auditRepo;
    private final UserRepository userRepo;
    public AuditService(AuditLogRepository a, UserRepository u) { auditRepo=a; userRepo=u; }
    public void log(String action, String entityType, String recordId, String userId) {
        auditRepo.save(AuditLog.builder()
            .action(action).entityType(entityType).recordId(recordId)
            .performedBy(userRepo.getReferenceById(userId)).build());
    }
}
"@

W "$b/service/NotificationService.java" @"
package com.debtpulse.service;
import com.debtpulse.entity.*;
import com.debtpulse.enums.NotifCategory;
import com.debtpulse.repository.*;
import org.springframework.stereotype.Service;
@Service
public class NotificationService {
    private final NotificationRepository notifRepo;
    private final UserRepository userRepo;
    public NotificationService(NotificationRepository n, UserRepository u) {
        notifRepo=n; userRepo=u;
    }
    public void sendToUser(String userId, String message, NotifCategory cat) {
        sendToUser(userId, message, cat, null);
    }
    public void sendToUser(String userId, String message, NotifCategory cat, String link) {
        notifRepo.save(Notification.builder()
            .user(userRepo.getReferenceById(userId))
            .message(message).category(cat).link(link).build());
    }
    public void notifyApprover(com.debtpulse.enums.ApprovalLevel level,
                                SettlementProposal s, String prefix) {
        com.debtpulse.enums.Role r = switch(level) {
            case L1 -> com.debtpulse.enums.Role.L1_APPROVER;
            case L2 -> com.debtpulse.enums.Role.L2_APPROVER;
            case L3 -> com.debtpulse.enums.Role.L3_APPROVER;
        };
        userRepo.findFirstByRole(r).ifPresent(ap ->
            sendToUser(ap.getUserId(),
                prefix + ": Settlement " + s.getProposalId() +
                " for " + s.getAccount().getBorrowerName() +
                " | Haircut: " + s.getHaircutPercent() + "%",
                NotifCategory.SETTLEMENT, "approval-queue"));
    }
}
"@

W "$b/service/AuthService.java" @"
package com.debtpulse.service;
import com.debtpulse.config.JwtTokenProvider;
import com.debtpulse.entity.User;
import com.debtpulse.enums.UserStatus;
import com.debtpulse.exception.UnauthorizedActionException;
import com.debtpulse.repository.UserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import java.util.Map;
@Service
public class AuthService {
    private final UserRepository userRepo;
    private final JwtTokenProvider jwt;
    private final PasswordEncoder encoder;
    public AuthService(UserRepository u, JwtTokenProvider j, PasswordEncoder e) {
        userRepo=u; jwt=j; encoder=e;
    }
    public Map<String,String> login(String email, String password) {
        User user = userRepo.findByEmail(email)
            .orElseThrow(() -> new UnauthorizedActionException("Invalid credentials"));
        if (!encoder.matches(password, user.getPasswordHash()))
            throw new UnauthorizedActionException("Invalid credentials");
        if (user.getStatus() != UserStatus.ACTIVE)
            throw new UnauthorizedActionException("Account is " + user.getStatus());
        return Map.of(
            "token", jwt.generateToken(user),
            "userId", user.getUserId(),
            "role", user.getRole().name(),
            "name", user.getFullName(),
            "branchId", user.getBranchId()
        );
    }
}
"@

W "$b/service/AccountService.java" @"
package com.debtpulse.service;
import com.debtpulse.entity.DelinquentAccount;
import com.debtpulse.enums.DpdBucket;
import com.debtpulse.repository.DelinquentAccountRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
@Service
public class AccountService {
    private final DelinquentAccountRepository repo;
    public AccountService(DelinquentAccountRepository repo) { this.repo = repo; }
    public DpdBucket classifyBucket(int dpd) {
        if (dpd <= 0)   return null;
        if (dpd <= 30)  return DpdBucket.X30;
        if (dpd <= 60)  return DpdBucket.X60;
        if (dpd <= 90)  return DpdBucket.X90;
        if (dpd <= 120) return DpdBucket.X120;
        if (dpd <= 180) return DpdBucket.X180;
        if (dpd <= 300) return DpdBucket.NPA;
        return DpdBucket.WRITE_OFF;
    }
    @Transactional
    public DelinquentAccount importAccount(DelinquentAccount account) {
        account.setBucket(classifyBucket(account.getDpd()));
        return repo.save(account);
    }
}
"@

W "$b/service/SettlementService.java" @"
package com.debtpulse.service;
import com.debtpulse.dto.request.SettlementRequest;
import com.debtpulse.entity.*;
import com.debtpulse.enums.*;
import com.debtpulse.exception.*;
import com.debtpulse.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.List;
@Service
public class SettlementService {
    private final SettlementProposalRepository settlementRepo;
    private final DelinquentAccountRepository accountRepo;
    private final UserRepository userRepo;
    private final NotificationService notifService;
    private final AuditService auditService;
    public SettlementService(SettlementProposalRepository s, DelinquentAccountRepository a,
        UserRepository u, NotificationService n, AuditService au) {
        settlementRepo=s; accountRepo=a; userRepo=u; notifService=n; auditService=au;
    }
    @Transactional
    public SettlementProposal submit(SettlementRequest req, String officerId) {
        BigDecimal haircut = req.outstanding()
            .subtract(req.settlementAmount())
            .divide(req.outstanding(), 4, RoundingMode.HALF_UP)
            .multiply(BigDecimal.valueOf(100))
            .setScale(2, RoundingMode.HALF_UP);
        List<ApprovalLevel> required = requiredLevels(haircut);
        ApprovalLevel reqLevel = required.get(required.size() - 1);
        SettlementProposal proposal = SettlementProposal.builder()
            .account(accountRepo.findById(req.accountId())
                .orElseThrow(() -> new ResourceNotFoundException("Account not found")))
            .settlementOfficer(userRepo.findById(officerId).orElseThrow())
            .outstandingAmount(req.outstanding())
            .settlementAmount(req.settlementAmount())
            .haircutPercent(haircut)
            .paymentDeadline(req.deadline())
            .requiredLevel(reqLevel)
            .currentStep(ApprovalLevel.L1)
            .notes(req.notes())
            .build();
        for (ApprovalLevel lvl : ApprovalLevel.values()) {
            userRepo.findFirstByRole(roleFor(lvl)).ifPresent(approver ->
                proposal.getApprovalSteps().add(ApprovalStep.builder()
                    .settlement(proposal).level(lvl).approver(approver)
                    .decision(required.contains(lvl) ? ApprovalDecision.PENDING : ApprovalDecision.SKIPPED)
                    .build()));
        }
        settlementRepo.save(proposal);
        notifService.notifyApprover(ApprovalLevel.L1, proposal, "ACTION REQUIRED");
        if (required.contains(ApprovalLevel.L2))
            notifService.notifyApprover(ApprovalLevel.L2, proposal, "UPCOMING - L2 needed after L1");
        if (required.contains(ApprovalLevel.L3))
            notifService.notifyApprover(ApprovalLevel.L3, proposal, "UPCOMING - L3 final needed");
        auditService.log("CREATE", "SettlementProposal", proposal.getProposalId(), officerId);
        return proposal;
    }
    @Transactional
    public void decide(String proposalId, ApprovalLevel level,
                       ApprovalDecision decision, String remarks, String approverId) {
        SettlementProposal s = settlementRepo.findById(proposalId)
            .orElseThrow(() -> new ResourceNotFoundException("Proposal not found"));
        if (s.getCurrentStep() != level)
            throw new UnauthorizedActionException("Level " + level + " is not active");
        ApprovalStep step = s.getApprovalSteps().stream()
            .filter(st -> st.getLevel() == level).findFirst()
            .orElseThrow(() -> new BusinessRuleException("Step not found", "STEP_NOT_FOUND"));
        step.setDecision(decision);
        step.setRemarks(remarks);
        step.setDecidedAt(LocalDateTime.now());
        auditService.log(decision.name(), "SettlementProposal", proposalId, approverId);
        if (decision == ApprovalDecision.REJECTED) {
            s.setStatus(SettlementStatus.REJECTED);
            s.setCurrentStep(null);
            notifService.sendToUser(s.getSettlementOfficer().getUserId(),
                "Settlement " + proposalId + " REJECTED at " + level,
                NotifCategory.SETTLEMENT, "settlements");
        } else {
            List<ApprovalLevel> required = requiredLevels(s.getHaircutPercent());
            int idx = required.indexOf(level);
            if (idx < required.size() - 1) {
                ApprovalLevel next = required.get(idx + 1);
                s.setCurrentStep(next);
                notifService.notifyApprover(next, s, "ACTION REQUIRED - approved by " + level);
                notifService.sendToUser(s.getSettlementOfficer().getUserId(),
                    "Settlement " + proposalId + " approved at " + level + ". Pending " + next,
                    NotifCategory.SETTLEMENT, "settlements");
            } else {
                s.setStatus(SettlementStatus.APPROVED);
                s.setCurrentStep(null);
                notifService.sendToUser(s.getSettlementOfficer().getUserId(),
                    "Settlement " + proposalId + " FULLY APPROVED. Deadline: " + s.getPaymentDeadline(),
                    NotifCategory.SETTLEMENT, "settlements");
                userRepo.findFirstByRole(Role.PORTFOLIO_MANAGER).ifPresent(pm ->
                    notifService.sendToUser(pm.getUserId(),
                        "Settlement " + proposalId + " approved. Haircut: " + s.getHaircutPercent() + "%",
                        NotifCategory.PORTFOLIO, "analytics"));
            }
        }
        settlementRepo.save(s);
    }
    public List<ApprovalLevel> requiredLevels(BigDecimal haircut) {
        if (haircut.compareTo(BigDecimal.TEN) < 0) return List.of(ApprovalLevel.L1);
        if (haircut.compareTo(BigDecimal.valueOf(25)) < 0)
            return List.of(ApprovalLevel.L1, ApprovalLevel.L2);
        return List.of(ApprovalLevel.L1, ApprovalLevel.L2, ApprovalLevel.L3);
    }
    private Role roleFor(ApprovalLevel lvl) {
        return switch(lvl) {
            case L1 -> Role.L1_APPROVER;
            case L2 -> Role.L2_APPROVER;
            case L3 -> Role.L3_APPROVER;
        };
    }
}
"@

Write-Host "Schedulers..." -ForegroundColor Yellow

W "$b/scheduler/PtpBreachScheduler.java" @"
package com.debtpulse.scheduler;
import com.debtpulse.enums.NotifCategory;
import com.debtpulse.enums.PtpStatus;
import com.debtpulse.enums.VisitStatus;
import com.debtpulse.repository.FieldVisitRepository;
import com.debtpulse.repository.PtpRepository;
import com.debtpulse.service.NotificationService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
@Component
public class PtpBreachScheduler {
    private static final Logger log = LoggerFactory.getLogger(PtpBreachScheduler.class);
    private final PtpRepository ptpRepo;
    private final NotificationService notifService;
    private final FieldVisitRepository visitRepo;
    public PtpBreachScheduler(PtpRepository p, NotificationService n, FieldVisitRepository v) {
        ptpRepo=p; notifService=n; visitRepo=v;
    }
    @Scheduled(cron = "0 0 8 * * ?")
    @Transactional
    public void markBreachedPtps() {
        var breached = ptpRepo.findByStatusAndCommitmentDateBefore(PtpStatus.ACTIVE, LocalDate.now());
        breached.forEach(ptp -> {
            ptp.setStatus(PtpStatus.BROKEN);
            notifService.sendToUser(ptp.getAgent().getUserId(),
                "PTP " + ptp.getPtpId() + " for " + ptp.getAccount().getBorrowerName() + " is BROKEN",
                NotifCategory.PTP, "ptp");
            long broken = ptpRepo.countByAccount_AccountIdAndStatus(
                ptp.getAccount().getAccountId(), PtpStatus.BROKEN);
            boolean visitExists = visitRepo.existsByAccount_AccountIdAndStatus(
                ptp.getAccount().getAccountId(), VisitStatus.SCHEDULED);
            if (broken >= 3 && !visitExists) {
                notifService.sendToUser(ptp.getAgent().getUserId(),
                    "ESCALATION: 3 broken PTPs on account " + ptp.getAccount().getAccountId(),
                    NotifCategory.ESCALATION, "fieldvisits");
            }
        });
        ptpRepo.saveAll(breached);
        log.info("PTP breach cron: {} marked BROKEN", breached.size());
    }
}
"@

W "$b/scheduler/DpdBucketScheduler.java" @"
package com.debtpulse.scheduler;
import com.debtpulse.repository.DelinquentAccountRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
@Component
public class DpdBucketScheduler {
    private static final Logger log = LoggerFactory.getLogger(DpdBucketScheduler.class);
    private final DelinquentAccountRepository repo;
    public DpdBucketScheduler(DelinquentAccountRepository repo) { this.repo = repo; }
    @Scheduled(cron = "0 30 0 * * ?")
    @Transactional
    public void incrementDpd() {
        int updated = repo.incrementDpdForActiveAccounts();
        log.info("DPD scheduler: incremented {} accounts", updated);
    }
}
"@

W "$b/scheduler/SettlementExpiryScheduler.java" @"
package com.debtpulse.scheduler;
import com.debtpulse.enums.NotifCategory;
import com.debtpulse.enums.SettlementStatus;
import com.debtpulse.repository.SettlementProposalRepository;
import com.debtpulse.service.NotificationService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
@Component
public class SettlementExpiryScheduler {
    private static final Logger log = LoggerFactory.getLogger(SettlementExpiryScheduler.class);
    private final SettlementProposalRepository repo;
    private final NotificationService notifService;
    public SettlementExpiryScheduler(SettlementProposalRepository r, NotificationService n) {
        repo=r; notifService=n;
    }
    @Scheduled(cron = "0 0 1 * * ?")
    @Transactional
    public void expireSettlements() {
        var expired = repo.findByStatusAndPaymentDeadlineBefore(
            SettlementStatus.APPROVED, LocalDate.now());
        expired.forEach(s -> {
            s.setStatus(SettlementStatus.EXPIRED);
            notifService.sendToUser(s.getSettlementOfficer().getUserId(),
                "Settlement " + s.getProposalId() + " EXPIRED. Escalate to Legal.",
                NotifCategory.SETTLEMENT, "settlements");
        });
        repo.saveAll(expired);
        log.info("Settlement expiry: {} proposals expired", expired.size());
    }
}
"@

Write-Host ""
Write-Host "Script 3 DONE - all files created." -ForegroundColor Cyan
Write-Host "Now run: .\4_controllers_resources.ps1" -ForegroundColor Yellow
