package com.debtpulse.exception;
import lombok.Getter;
@Getter
public class BusinessRuleException extends RuntimeException {
    private final String ruleCode;
    public BusinessRuleException(String msg, String ruleCode) { super(msg); this.ruleCode = ruleCode; }
}