package com.debtpulse.dto.request;
import com.debtpulse.enums.ContactChannel;
import com.debtpulse.enums.ContactOutcome;
import jakarta.validation.constraints.*;
import java.time.LocalDate;
public record ContactAttemptRequest(@NotBlank String accountId, @NotNull ContactChannel channel, @NotNull ContactOutcome outcome, LocalDate attemptDate, String notes) {}