package com.superschool.repository;

import com.superschool.entity.HelpComment;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface HelpCommentRepository extends JpaRepository<HelpComment, Long> {

    List<HelpComment> findByHelpIdOrderByCreateTimeAsc(Long helpId);

    long countByHelpId(Long helpId);

    void deleteByHelpId(Long helpId);
}
