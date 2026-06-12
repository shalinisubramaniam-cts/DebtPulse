$p = (Get-Location).Path
function W($rel, $txt) {
    $full = Join-Path $p $rel.Replace('/', '\')
    $dir  = Split-Path $full
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($full, $txt, [System.Text.Encoding]::UTF8)
    Write-Host ("  OK: " + (Split-Path $rel -Leaf)) -ForegroundColor Green
}
$b = "src/main/java/com/debtpulse"
Write-Host "Creating enums..." -ForegroundColor Yellow
W "$b/enums/Role.java" "package com.debtpulse.enums;`npublic enum Role { COLLECTIONS_AGENT, FIELD_OFFICER, LEGAL_OFFICER, SETTLEMENT_OFFICER, L1_APPROVER, L2_APPROVER, L3_APPROVER, PORTFOLIO_MANAGER, ADMIN }"
W "$b/enums/DpdBucket.java" "package com.debtpulse.enums;`npublic enum DpdBucket { X30, X60, X90, X120, X180, NPA, WRITE_OFF }"
W "$b/enums/AccountStatus.java" "package com.debtpulse.enums;`npublic enum AccountStatus { ACTIVE, SETTLED, LEGAL, WRITE_OFF, CLOSED }"
W "$b/enums/PtpStatus.java" "package com.debtpulse.enums;`npublic enum PtpStatus { ACTIVE, KEPT, BROKEN, PARTIAL, RESCHEDULED }"
W "$b/enums/ContactOutcome.java" "package com.debtpulse.enums;`npublic enum ContactOutcome { CONNECTED, NOT_CONNECTED, BUSY_TONE, NUMBER_INVALID, REFUSED, DISCONNECTED }"
W "$b/enums/ContactChannel.java" "package com.debtpulse.enums;`npublic enum ContactChannel { CALL, SMS, EMAIL, VISIT, LETTER }"
W "$b/enums/VisitStatus.java" "package com.debtpulse.enums;`npublic enum VisitStatus { SCHEDULED, COMPLETED, MISSED, BORROWER_ABSENT, REFUSED }"
W "$b/enums/AssetCondition.java" "package com.debtpulse.enums;`npublic enum AssetCondition { GOOD, FAIR, POOR, NOT_FOUND }"
W "$b/enums/VerificationStatus.java" "package com.debtpulse.enums;`npublic enum VerificationStatus { VERIFIED, UNVERIFIED, DISPUTED, NOT_TRACEABLE }"
W "$b/enums/SettlementStatus.java" "package com.debtpulse.enums;`npublic enum SettlementStatus { PENDING_APPROVAL, APPROVED, REJECTED, PAID, EXPIRED }"
W "$b/enums/ApprovalLevel.java" "package com.debtpulse.enums;`npublic enum ApprovalLevel { L1, L2, L3 }"
W "$b/enums/ApprovalDecision.java" "package com.debtpulse.enums;`npublic enum ApprovalDecision { PENDING, APPROVED, REJECTED, SKIPPED }"
W "$b/enums/CaseType.java" "package com.debtpulse.enums;`npublic enum CaseType { CIVIL_SUIT, ARBITRATION_PROCEEDING, DRT_FILING, CRIMINAL_COMPLAINT, SARFAESI_ACTION }"
W "$b/enums/CaseStatus.java" "package com.debtpulse.enums;`npublic enum CaseStatus { FILED, PENDING, HEARING_SCHEDULED, DECREED, WITHDRAWN }"
W "$b/enums/HearingOutcome.java" "package com.debtpulse.enums;`npublic enum HearingOutcome { ADJOURNED, PARTIALLY_HEARD, ORDER_PASSED, DISMISSED, SETTLED }"
W "$b/enums/OrderType.java" "package com.debtpulse.enums;`npublic enum OrderType { ATTACHMENT_ORDER, GARNISHEE_ORDER, EVICTION_ORDER, AUCTION_ORDER }"
W "$b/enums/OrderStatus.java" "package com.debtpulse.enums;`npublic enum OrderStatus { ISSUED, IN_EXECUTION, EXECUTED, CHALLENGED, VACATED }"
W "$b/enums/NotifCategory.java" "package com.debtpulse.enums;`npublic enum NotifCategory { PTP, FIELD_VISIT, SETTLEMENT, LEGAL, ESCALATION, PORTFOLIO }"
W "$b/enums/RestructuringStatus.java" "package com.debtpulse.enums;`npublic enum RestructuringStatus { DRAFT, PENDING_APPROVAL, APPROVED, REJECTED }"
W "$b/enums/UserStatus.java" "package com.debtpulse.enums;`npublic enum UserStatus { ACTIVE, INACTIVE, SUSPENDED }"
Write-Host "20 enums done" -ForegroundColor Green
