# =====================================================
# DebtPulse Script 1 of 4 — Setup + Enums + Main App
# Run from: C:\Users\2507306\projects\debtpulse-backend
# =====================================================
Write-Host ""
Write-Host "DebtPulse Auto-Setup — Script 1 of 4" -ForegroundColor Cyan
Write-Host "Creating folder structure..." -ForegroundColor Yellow

$BASE = "src/main/java/com/debtpulse"
$RES  = "src/main/resources"

# Create all directories
$dirs = @(
    "$BASE/config",
    "$BASE/entity",
    "$BASE/enums",
    "$BASE/repository",
    "$BASE/dto/request",
    "$BASE/dto/response",
    "$BASE/mapper",
    "$BASE/service",
    "$BASE/scheduler",
    "$BASE/controller",
    "$BASE/exception",
    "$RES/db/migration"
)
foreach ($d in $dirs) {
    New-Item -ItemType Directory -Path $d -Force | Out-Null
    Write-Host "  Dir: $d" -ForegroundColor DarkGray
}
Write-Host "All folders created." -ForegroundColor Green
Write-Host ""
Write-Host "Creating enums..." -ForegroundColor Yellow

Set-Content -Path "src/main/java/com/debtpulse/DebtPulseApplication.java" -Encoding UTF8 -Value @'
package com.debtpulse;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class DebtPulseApplication {
    public static void main(String[] args) {
        SpringApplication.run(DebtPulseApplication.class, args);
    }
}
'@
Write-Host "  Created: DebtPulseApplication.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/Role.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum Role {
    COLLECTIONS_AGENT, FIELD_OFFICER, LEGAL_OFFICER,
    SETTLEMENT_OFFICER, L1_APPROVER, L2_APPROVER, L3_APPROVER,
    PORTFOLIO_MANAGER, ADMIN
}
'@
Write-Host "  Created: Role.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/DpdBucket.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum DpdBucket { X30, X60, X90, X120, X180, NPA, WRITE_OFF }
'@
Write-Host "  Created: DpdBucket.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/AccountStatus.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum AccountStatus { ACTIVE, SETTLED, LEGAL, WRITE_OFF, CLOSED }
'@
Write-Host "  Created: AccountStatus.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/PtpStatus.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum PtpStatus { ACTIVE, KEPT, BROKEN, PARTIAL, RESCHEDULED }
'@
Write-Host "  Created: PtpStatus.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/ContactOutcome.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum ContactOutcome {
    CONNECTED, NOT_CONNECTED, BUSY_TONE, NUMBER_INVALID, REFUSED, DISCONNECTED
}
'@
Write-Host "  Created: ContactOutcome.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/ContactChannel.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum ContactChannel { CALL, SMS, EMAIL, VISIT, LETTER }
'@
Write-Host "  Created: ContactChannel.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/VisitStatus.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum VisitStatus { SCHEDULED, COMPLETED, MISSED, BORROWER_ABSENT, REFUSED }
'@
Write-Host "  Created: VisitStatus.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/AssetCondition.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum AssetCondition { GOOD, FAIR, POOR, NOT_FOUND }
'@
Write-Host "  Created: AssetCondition.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/VerificationStatus.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum VerificationStatus { VERIFIED, UNVERIFIED, DISPUTED, NOT_TRACEABLE }
'@
Write-Host "  Created: VerificationStatus.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/SettlementStatus.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum SettlementStatus { PENDING_APPROVAL, APPROVED, REJECTED, PAID, EXPIRED }
'@
Write-Host "  Created: SettlementStatus.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/ApprovalLevel.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum ApprovalLevel { L1, L2, L3 }
'@
Write-Host "  Created: ApprovalLevel.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/ApprovalDecision.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum ApprovalDecision { PENDING, APPROVED, REJECTED, SKIPPED }
'@
Write-Host "  Created: ApprovalDecision.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/CaseType.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum CaseType {
    CIVIL_SUIT, ARBITRATION_PROCEEDING, DRT_FILING, CRIMINAL_COMPLAINT, SARFAESI_ACTION
}
'@
Write-Host "  Created: CaseType.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/CaseStatus.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum CaseStatus { FILED, PENDING, HEARING_SCHEDULED, DECREED, WITHDRAWN }
'@
Write-Host "  Created: CaseStatus.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/HearingOutcome.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum HearingOutcome { ADJOURNED, PARTIALLY_HEARD, ORDER_PASSED, DISMISSED, SETTLED }
'@
Write-Host "  Created: HearingOutcome.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/OrderType.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum OrderType { ATTACHMENT_ORDER, GARNISHEE_ORDER, EVICTION_ORDER, AUCTION_ORDER }
'@
Write-Host "  Created: OrderType.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/OrderStatus.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum OrderStatus { ISSUED, IN_EXECUTION, EXECUTED, CHALLENGED, VACATED }
'@
Write-Host "  Created: OrderStatus.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/NotifCategory.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum NotifCategory { PTP, FIELD_VISIT, SETTLEMENT, LEGAL, ESCALATION, PORTFOLIO }
'@
Write-Host "  Created: NotifCategory.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/RestructuringStatus.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum RestructuringStatus { DRAFT, PENDING_APPROVAL, APPROVED, REJECTED }
'@
Write-Host "  Created: RestructuringStatus.java" -ForegroundColor Green

Set-Content -Path "$BASE/enums/UserStatus.java" -Encoding UTF8 -Value @'
package com.debtpulse.enums;
public enum UserStatus { ACTIVE, INACTIVE, SUSPENDED }
'@
Write-Host "  Created: UserStatus.java" -ForegroundColor Green

Write-Host ""
Write-Host "Script 1 DONE — 20 enums + main app created." -ForegroundColor Cyan
Write-Host "Now run: 2_entities.ps1" -ForegroundColor Yellow
