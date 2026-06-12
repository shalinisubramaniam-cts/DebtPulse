package com.debtpulse.repository;
import com.debtpulse.entity.Notification;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface NotificationRepository extends JpaRepository<Notification, String> {
    List<Notification> findByUser_UserIdOrderByCreatedAtDesc(String userId);
    long countByUser_UserIdAndStatus(String userId, String status);
}