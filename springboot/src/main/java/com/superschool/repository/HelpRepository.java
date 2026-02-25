package com.superschool.repository;

import com.superschool.entity.Help;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface HelpRepository extends JpaRepository<Help, Long> {

    List<Help> findAllByOrderByCreateTimeDesc();

    List<Help> findByCreatorIdOrderByCreateTimeDesc(Long creatorId);
}
