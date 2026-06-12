package com.debtpulse.dto.request;
import com.debtpulse.enums.ApprovalDecision;
import jakarta.validation.constraints.NotNull;
public record ApprovalDecisionRequest(@NotNull ApprovalDecision decision, String remarks) {}