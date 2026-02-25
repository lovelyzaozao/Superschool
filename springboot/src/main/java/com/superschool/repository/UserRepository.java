package com.superschool.repository;

import com.superschool.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByPhone(String phone);

    Optional<User> findByEmail(String email);

    boolean existsByPhone(String phone);

    boolean existsByEmail(String email);

    Optional<User> findByPhoneAndPassword(String phone, String password);

    Optional<User> findByEmailAndPassword(String email, String password);
}
