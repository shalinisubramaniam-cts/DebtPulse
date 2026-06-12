package com.debtpulse.repository;
import com.debtpulse.entity.RecoveryOrder;
import org.springframework.data.jpa.repository.JpaRepository;
public interface RecoveryOrderRepository extends JpaRepository<RecoveryOrder, String> {}