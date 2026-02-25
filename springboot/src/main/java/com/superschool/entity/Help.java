package com.superschool.entity;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Entity
@Table(name = "help", indexes = {
        @Index(name = "idx_creator_id", columnList = "creator_id"),
        @Index(name = "idx_create_time", columnList = "create_time")
})
@Data
public class Help {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String content;

    @Lob
    @Column(name = "image_url", columnDefinition = "LONGTEXT")
    private String imageUrl;

    @Column(name = "creator_id", nullable = false)
    private Long creatorId;

    @Column(name = "create_time", nullable = false, updatable = false)
    private LocalDateTime createTime = LocalDateTime.now();

    @Column(name = "update_time", nullable = false)
    private LocalDateTime updateTime = LocalDateTime.now();

    @Column(name = "like_count", nullable = false)
    private long likeCount = 0;

    @Column(name = "favorite_count", nullable = false)
    private long favoriteCount = 0;

    @Column(name = "share_count", nullable = false)
    private long shareCount = 0;

    @PreUpdate
    public void preUpdate() {
        this.updateTime = LocalDateTime.now();
    }
}
