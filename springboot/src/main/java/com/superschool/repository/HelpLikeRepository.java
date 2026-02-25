package com.superschool.repository;

import com.superschool.entity.HelpLike;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface HelpLikeRepository extends JpaRepository<HelpLike, Long> {

    boolean existsByHelpIdAndUserId(Long helpId, Long userId);

    void deleteByHelpIdAndUserId(Long helpId, Long userId);

    List<HelpLike> findByUserIdOrderByCreateTimeDesc(Long userId);
}
