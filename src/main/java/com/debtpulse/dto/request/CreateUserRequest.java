package com.debtpulse.dto.request;
import com.debtpulse.enums.Role;
import jakarta.validation.constraints.*;
public record CreateUserRequest(
    @NotBlank String fullName,
    @NotBlank @Email String email,
    @NotBlank String password,
    @NotNull Role role,
    String branchId
) {}