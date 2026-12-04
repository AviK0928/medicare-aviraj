package com.medicare.user.repository;
import com.medicare.user.entity.Role;
import com.medicare.user.entity.User;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {

    String SEARCH_WHERE = """
        FROM User u
        WHERE u.role IN :roles
          AND (:q = '' OR lower(u.name) LIKE CONCAT('%', :q, '%')
               OR lower(u.email) LIKE CONCAT('%', :q, '%')
               OR u.phone LIKE CONCAT('%', :q, '%'))
          AND (:activeFilter = 'all'
               OR (:activeFilter = 'active' AND u.active = true)
               OR (:activeFilter = 'inactive' AND u.active = false))
        """;

    Optional<User> findByEmail(String email);

    boolean existsByEmail(String email);

    @Query(value = "SELECT u " + SEARCH_WHERE, countQuery = "SELECT count(u) " + SEARCH_WHERE)
    Page<User> search(@Param("roles") Collection<Role> roles, @Param("q") String q,
                      @Param("activeFilter") String activeFilter, Pageable pageable);

    List<User> findTop5ByRoleOrderByCreatedAtDescIdDesc(Role role);
}