package com.debtpulse.service;
import com.debtpulse.config.JwtTokenProvider;
import com.debtpulse.entity.User;
import com.debtpulse.enums.UserStatus;
import com.debtpulse.exception.UnauthorizedActionException;
import com.debtpulse.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import java.util.LinkedHashMap;
import java.util.Map;
@Service
public class AuthService {
    private static final Logger log = LoggerFactory.getLogger(AuthService.class);
    private final UserRepository userRepo;
    private final JwtTokenProvider jwt;
    private final PasswordEncoder encoder;
    public AuthService(UserRepository u, JwtTokenProvider j, PasswordEncoder e) { userRepo=u; jwt=j; encoder=e; }
    public Map<String,String> login(String email, String password) {
        log.info("Login attempt for: {}", email);
        User user = userRepo.findByEmail(email)
            .orElseThrow(() -> new UnauthorizedActionException("Invalid credentials"));
        log.info("User found: {} status={}", email, user.getStatus());
        boolean matches = encoder.matches(password, user.getPasswordHash());
        log.info("Password matches: {}", matches);
        if (!matches) throw new UnauthorizedActionException("Invalid credentials");
        if (user.getStatus() != UserStatus.ACTIVE)
            throw new UnauthorizedActionException("Account is " + user.getStatus());
        Map<String,String> res = new LinkedHashMap<>();
        res.put("token", jwt.generateToken(user));
        res.put("userId", user.getUserId());
        res.put("role", user.getRole().name());
        res.put("name", user.getFullName());
        res.put("branchId", user.getBranchId());
        return res;
    }
}