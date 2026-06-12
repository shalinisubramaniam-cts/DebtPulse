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