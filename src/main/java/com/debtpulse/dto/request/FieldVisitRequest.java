package com.debtpulse.dto.request;
import jakarta.validation.constraints.*;
import java.time.LocalDate;
public record FieldVisitRequest(
    @NotBlank String accountId,
    @NotNull LocalDate scheduledDate,
    String notes
) {}