package com.debtpulse.dto.request;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;
public record PtpRequest(
    @NotBlank String accountId,
    @NotNull @Positive BigDecimal ptpAmount,
    @NotNull LocalDate commitmentDate,
    String notes
) {}