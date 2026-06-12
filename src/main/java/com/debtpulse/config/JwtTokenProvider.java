package com.debtpulse.config;
import com.debtpulse.entity.User;
import io.jsonwebtoken.*;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import org.springframework.stereotype.Component;
import javax.crypto.SecretKey;
import java.util.Date;
@Component
public class JwtTokenProvider {
    private static final String SECRET = "404E635266556A586E3272357538782F413F4428472B4B6250645367566B5970";
    private static final long EXPIRY = 86400000L;
    public String generateToken(User user) {
        return Jwts.builder().subject(user.getUserId()).claim("role", user.getRole().name()).claim("branchId", user.getBranchId()).claim("name", user.getFullName()).issuedAt(new Date()).expiration(new Date(System.currentTimeMillis() + EXPIRY)).signWith(getKey()).compact();
    }
    public Claims extractClaims(String token) {
        return Jwts.parser().verifyWith(getKey()).build().parseSignedClaims(token).getPayload();
    }
    public boolean isValid(String token) {
        try { extractClaims(token); return true; } catch (Exception e) { System.out.println("JWT INVALID: " + e.getMessage()); return false; }
    }
    private SecretKey getKey() { return Keys.hmacShaKeyFor(Decoders.BASE64.decode(SECRET)); }
}