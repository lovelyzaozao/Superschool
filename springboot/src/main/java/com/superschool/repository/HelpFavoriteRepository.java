package com.superschool.repository;

import com.superschool.entity.HelpFavorite;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface HelpFavoriteRepository extends JpaRepository<HelpFavorite, Long> {

    boolean existsByHelpIdAndUserId(Long helpId, Long userId);

    void deleteByHelpIdAndUserId(Long helpId, Long userId);

    List<HelpFavorite> findByUserIdOrderByCreateTimeDesc(Long userId);
}
