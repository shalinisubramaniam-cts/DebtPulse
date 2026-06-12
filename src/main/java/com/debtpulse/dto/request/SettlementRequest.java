package com.debtpulse.dto.request;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;
public record SettlementRequest(@NotBlank String accountId, @NotNull @Positive BigDecimal outstanding, @NotNull @Positive BigDecimal settlementAmount, @NotNull LocalDate deadline, String notes) {}