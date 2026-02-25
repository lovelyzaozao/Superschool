package com.superschool.entity;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Entity
@Table(name = "help_comment", indexes = {
        @Index(name = "idx_help_id", columnList = "help_id"),
        @Index(name = "idx_user_id", columnList = "user_id"),
        @Index(name = "idx_create_time", columnList = "create_time")
})
@Data
public class HelpComment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "help_id", nullable = false)
    private Long helpId;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(nullable = false, length = 500)
    private String content;

    @Column(name = "create_time", nullable = false, updatable = false)
    private LocalDateTime createTime = LocalDateTime.now();
}
