package com.debtpulse.config;
import io.jsonwebtoken.Claims;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import java.io.IOException;
import java.util.List;
@Component
public class JwtAuthFilter extends OncePerRequestFilter {
    private final JwtTokenProvider jwt;
    public JwtAuthFilter(JwtTokenProvider jwt) { this.jwt = jwt; }
    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain) throws ServletException, IOException {
        String header = req.getHeader("Authorization");
        System.out.println("AUTH HEADER: " + header);
        if (header != null && header.startsWith("Bearer ")) {
            String token = header.substring(7);
            System.out.println("TOKEN LENGTH: " + token.length());
            boolean valid = jwt.isValid(token);
            System.out.println("TOKEN VALID: " + valid);
            if (valid) {
                Claims c = jwt.extractClaims(token);
                System.out.println("SUBJECT: " + c.getSubject() + " ROLE: " + c.get("role"));
                var auth = new UsernamePasswordAuthenticationToken(c.getSubject(), null, List.of(new SimpleGrantedAuthority("ROLE_" + c.get("role"))));
                SecurityContextHolder.getContext().setAuthentication(auth);
            }
        } else {
            System.out.println("NO BEARER TOKEN FOUND");
        }
        chain.doFilter(req, res);
    }
}