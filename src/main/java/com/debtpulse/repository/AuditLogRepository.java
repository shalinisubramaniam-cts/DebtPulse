package com.debtpulse.repository;
import com.debtpulse.entity.AuditLog;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface AuditLogRepository extends JpaRepository<AuditLog, String> {
    List<AuditLog> findByEntityTypeOrderByTimestampDesc(String entityType);
}