package com.superschool.entity;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Entity
@Table(name = "help_favorite", uniqueConstraints = {
        @UniqueConstraint(name = "uk_help_user_favorite", columnNames = {"help_id", "user_id"})
}, indexes = {
        @Index(name = "idx_help_id", columnList = "help_id"),
        @Index(name = "idx_user_id", columnList = "user_id")
})
@Data
public class HelpFavorite {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "help_id", nullable = false)
    private Long helpId;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(name = "create_time", nullable = false, updatable = false)
    private LocalDateTime createTime = LocalDateTime.now();
}
