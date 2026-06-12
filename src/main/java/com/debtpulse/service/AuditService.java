package com.debtpulse.service;
import com.debtpulse.entity.AuditLog;
import com.debtpulse.repository.AuditLogRepository;
import com.debtpulse.repository.UserRepository;
import org.springframework.stereotype.Service;
@Service
public class AuditService {
    private final AuditLogRepository auditRepo;
    private final UserRepository userRepo;
    public AuditService(AuditLogRepository a, UserRepository u) { auditRepo=a; userRepo=u; }
    public void log(String action, String entityType, String recordId, String userId) {
        auditRepo.save(AuditLog.builder().action(action).entityType(entityType).recordId(recordId).performedBy(userRepo.getReferenceById(userId)).build());
    }
}