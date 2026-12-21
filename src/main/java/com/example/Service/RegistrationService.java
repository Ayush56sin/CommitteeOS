package com.example.Service;

import com.example.Entity.Login;
import com.example.Entity.Users;
import com.example.Repository.LoginRepository;
import com.example.Repository.RolesRepository;
import com.example.Repository.UsersRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class RegistrationService {
    @org.springframework.beans.factory.annotation.Value("${app.review-students:false}")
    private boolean reviewStudents;

    public boolean requiresReview() {
        return reviewStudents;
    }

    private final LoginRepository logins;
    private final UsersRepository users;
    private final RolesRepository roles;
    private final PasswordEncoder passwords;

    public RegistrationService(LoginRepository logins, UsersRepository users,
                               RolesRepository roles, PasswordEncoder passwords) {
        this.logins = logins;
        this.users = users;
        this.roles = roles;
        this.passwords = passwords;
    }

    @Transactional
    public Login register(String email, String name, String password) {
        if (logins.existsByEmail(email)) {
            throw new IllegalStateException("Email already exists");
        }
        Login login = new Login(email, passwords.encode(password), "STUDENT");
        login.setRoleRef(roles.findByRoleName("STUDENT").stream().findFirst()
                .orElseThrow(() -> new IllegalStateException("Registration is temporarily unavailable")));
        logins.save(login);
        Users profile = new Users(login, name.strip());
        if (reviewStudents) profile.setAccountStatus("PENDING");
        users.save(profile);
        return login;
    }
}
