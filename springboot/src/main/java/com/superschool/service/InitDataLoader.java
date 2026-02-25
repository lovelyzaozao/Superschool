package com.superschool.service;

import com.superschool.entity.User;
import com.superschool.repository.UserRepository;

import java.util.Optional;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
public class InitDataLoader implements CommandLineRunner {

    private final UserRepository userRepository;

    public InitDataLoader(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    private static final String ADMIN_PHONE = "17313097843";
    private static final String ADMIN_EMAIL = "1710760246@qq.com";

    @Override
    public void run(String... args) {
        Optional<User> admin = userRepository.findByPhone(ADMIN_PHONE)
                .or(() -> userRepository.findByEmail(ADMIN_EMAIL));
        if (admin.isPresent()) {
            User u = admin.get();
            boolean needSave = false;
            if (u.getPhone() == null || !ADMIN_PHONE.equals(u.getPhone())) {
                u.setPhone(ADMIN_PHONE);
                needSave = true;
            }
            if (u.getEmail() == null || !ADMIN_EMAIL.equals(u.getEmail())) {
                u.setEmail(ADMIN_EMAIL);
                needSave = true;
            }
            if (u.getPassword() == null || !"123456".equals(u.getPassword())) {
                u.setPassword("123456");
                needSave = true;
            }
            if (u.getRole() != User.Role.ADMIN) {
                u.setRole(User.Role.ADMIN);
                needSave = true;
            }
            if (needSave) {
                userRepository.save(u);
                System.out.println("默认管理员已更新: 手机号 17313097843, 密码 123456");
            }
        } else {
            User newAdmin = new User();
            newAdmin.setName("系统管理员");
            newAdmin.setAge(0);
            newAdmin.setPhone(ADMIN_PHONE);
            newAdmin.setEmail(ADMIN_EMAIL);
            newAdmin.setPassword("123456");
            newAdmin.setRole(User.Role.ADMIN);
            userRepository.save(newAdmin);
            System.out.println("默认管理员已创建: 手机号 17313097843, 密码 123456");
        }
    }
}
