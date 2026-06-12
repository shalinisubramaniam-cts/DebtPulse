package com.debtpulse.controller;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/api/util")
public class HashController {
    @GetMapping("/hash")
    public String hash(@RequestParam String raw) {
        return new BCryptPasswordEncoder().encode(raw);
    }
}