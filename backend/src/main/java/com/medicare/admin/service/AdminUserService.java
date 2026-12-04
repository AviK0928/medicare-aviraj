package com.medicare.admin.service;

import com.medicare.admin.dto.AdminCreateUserRequest;
import com.medicare.admin.dto.AdminUpdateUserRequest;
import com.medicare.admin.dto.AdminUserView;
import com.medicare.auth.security.AuthUser;
import com.medicare.common.ApiException;
import com.medicare.common.PageResponse;
import com.medicare.doctor.dto.DoctorSettings;
import com.medicare.doctor.entity.Doctor;
import com.medicare.doctor.repository.DoctorRepository;
import com.medicare.doctor.service.DoctorService;
import com.medicare.patient.dto.PatientProfile;
import com.medicare.patient.entity.Patient;
import com.medicare.patient.repository.PatientRepository;
import com.medicare.user.entity.Role;
import com.medicare.user.entity.User;
import com.medicare.user.repository.UserRepository;
import lombok.RequiredArgsConstructor;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.EnumSet;
import java.util.List;
import java.util.Locale;

@Service
@RequiredArgsConstructor
public class AdminUserService {

    private static final int PAGE_SIZE = 10;

    private final UserRepository userRepository;
    private final PatientRepository patientRepository;
    private final DoctorRepository doctorRepository;
    private final DoctorService doctorService;
    private final PasswordEncoder passwordEncoder;

    @Transactional(readOnly = true)
    public PageResponse<AdminUserView> list(Role role, String q, Boolean active, int page) {
        String activeFilter = active == null ? "all" : (active ? "active" : "inactive");
        return PageResponse.of(userRepository.search(
                        role == null ? EnumSet.allOf(Role.class) : List.of(role),
                        q == null ? "" : q.trim().toLowerCase(Locale.ROOT), activeFilter,
                        PageRequest.of(Math.max(page, 0), PAGE_SIZE, Sort.by(Sort.Direction.DESC, "createdAt")))
                .map(this::toView));
    }

    @Transactional(readOnly = true)
    public AdminUserView get(Long id) {
        return toView(find(id));
    }

    @Transactional
    public AdminUserView create(AdminCreateUserRequest req) {
        if (req.role() == Role.ADMIN) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Admin accounts cannot be created here");
        }
        if (req.role() == Role.DOCTOR && req.doctor() == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Doctor details are required for a doctor account");
        }
        String email = req.email().trim().toLowerCase(Locale.ROOT);
        if (userRepository.existsByEmail(email)) {
            throw new ApiException(HttpStatus.CONFLICT, "Email is already registered");
        }

        User user = new User();
        user.setName(req.name().trim());
        user.setEmail(email);
        user.setPasswordHash(passwordEncoder.encode(req.password()));
        user.setPhone(req.phone());
        user.setRole(req.role());
        userRepository.save(user);

        if (req.role() == Role.PATIENT) {
            Patient p = new Patient();
            p.setUser(user);
            if (req.patient() != null) {
                req.patient().applyTo(p);
            }
            patientRepository.save(p);
        } else if (req.role() == Role.DOCTOR) {
            Doctor d = new Doctor();
            d.setUser(user);
            d.setRating(java.math.BigDecimal.ZERO);
            doctorService.applyProfile(d, req.doctor());
            doctorRepository.save(d);
        }
        return toView(user);
    }

    @Transactional
    public AdminUserView update(Long id, AdminUpdateUserRequest req) {
        User user = find(id);
        user.setName(req.name().trim());
        user.setPhone(req.phone());

        if (user.getRole() == Role.PATIENT && req.patient() != null) {
            req.patient().applyTo(patientRepository.findByUserId(id)
                    .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Patient profile not found")));
        }
        if (user.getRole() == Role.DOCTOR && req.doctor() != null) {
            doctorService.applyProfile(doctorRepository.findByUserId(id)
                    .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Doctor profile not found")), req.doctor());
        }
        return toView(user);
    }

    @Transactional
    public AdminUserView setActive(AuthUser me, Long id, boolean active) {
        if (me.id().equals(id) && !active) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "You cannot deactivate your own account");
        }
        User user = find(id);
        user.setActive(active);
        return toView(user);
    }

    private AdminUserView toView(User u) {
        PatientProfile patient = u.getRole() == Role.PATIENT
                ? patientRepository.findByUserId(u.getId()).map(PatientProfile::from).orElse(null)
                : null;
        DoctorSettings doctor = u.getRole() == Role.DOCTOR
                ? doctorRepository.findByUserId(u.getId()).map(DoctorSettings::from).orElse(null)
                : null;
        return new AdminUserView(u.getId(), u.getName(), u.getEmail(), u.getPhone(), u.getRole(), u.isActive(),
                u.getCreatedAt(), patient, doctor);
    }

    private User find(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "User not found"));
    }
}