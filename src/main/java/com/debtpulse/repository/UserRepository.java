package com.debtpulse.repository;
import com.debtpulse.entity.User;
import com.debtpulse.enums.Role;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
public interface UserRepository extends JpaRepository<User, String> {
    Optional<User> findByEmail(String email);
    Optional<User> findFirstByRole(Role role);
}