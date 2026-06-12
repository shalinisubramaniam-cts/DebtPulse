package com.debtpulse.entity;
import jakarta.persistence.*;
import lombok.*;
@Entity @Table(name = "borrower_contact")
@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class BorrowerContact {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private String contactId;
    @ManyToOne @JoinColumn(name = "account_id") private DelinquentAccount account;
    private String contactType;
    private String name;
    private String phone;
    private String relationship;
    @Builder.Default private String status = "ACTIVE";
}