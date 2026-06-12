package com.debtpulse.service;
import com.debtpulse.entity.*;
import com.debtpulse.enums.NotifCategory;
import com.debtpulse.repository.*;
import org.springframework.stereotype.Service;
@Service
public class NotificationService {
    private final NotificationRepository notifRepo;
    private final UserRepository userRepo;
    public NotificationService(NotificationRepository n, UserRepository u) { notifRepo=n; userRepo=u; }
    public void sendToUser(String userId, String message, NotifCategory cat) { sendToUser(userId, message, cat, null); }
    public void sendToUser(String userId, String message, NotifCategory cat, String link) {
        notifRepo.save(Notification.builder().user(userRepo.getReferenceById(userId)).message(message).category(cat).link(link).build());
    }
    public void notifyApprover(com.debtpulse.enums.ApprovalLevel level, SettlementProposal s, String prefix) {
        com.debtpulse.enums.Role r = switch(level) {
            case L1 -> com.debtpulse.enums.Role.L1_APPROVER;
            case L2 -> com.debtpulse.enums.Role.L2_APPROVER;
            case L3 -> com.debtpulse.enums.Role.L3_APPROVER;
        };
        userRepo.findFirstByRole(r).ifPresent(ap -> sendToUser(ap.getUserId(), prefix + ": Settlement " + s.getProposalId() + " for " + s.getAccount().getBorrowerName() + " | Haircut: " + s.getHaircutPercent() + "%", NotifCategory.SETTLEMENT, "approval-queue"));
    }
}