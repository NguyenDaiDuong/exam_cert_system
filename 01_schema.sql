-- Tạo và sử dụng cơ sở dữ liệu
CREATE DATABASE IF NOT EXISTS `exam_cert_management`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `exam_cert_management`;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- =====================================================================
-- NHÓM 1: PHÂN QUYỀN, NGƯỜI DÙNG & NHẬT KÝ (PHÂN HỆ 9 & 10)
-- =====================================================================

CREATE TABLE `roles` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(50) NOT NULL COMMENT 'ADMIN, EXAM_STAFF, ACCOUNTANT, PROCTOR',
  `name` VARCHAR(100) NOT NULL,
  `description` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_roles_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `permissions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `module_code` VARCHAR(50) NOT NULL,
  `action_code` VARCHAR(50) NOT NULL COMMENT 'VIEW, CREATE, EDIT, DELETE, APPROVE, EXPORT',
  `name` VARCHAR(150) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_permissions_module_action` (`module_code`, `action_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `role_permissions` (
  `role_id` BIGINT UNSIGNED NOT NULL,
  `permission_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`role_id`, `permission_id`),
  CONSTRAINT `fk_rp_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rp_permission` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `role_id` BIGINT UNSIGNED NOT NULL,
  `username` VARCHAR(100) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `full_name` VARCHAR(150) NOT NULL,
  `staff_code` VARCHAR(50) DEFAULT NULL COMMENT 'Mã GV/NV nội bộ',
  `email` VARCHAR(150) DEFAULT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `last_login_at` DATETIME DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_users_username` (`username`),
  UNIQUE KEY `uk_users_staff_code` (`staff_code`),
  KEY `idx_users_role_id` (`role_id`),
  CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `audit_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED DEFAULT NULL,
  `action` VARCHAR(100) NOT NULL,
  `table_name` VARCHAR(100) NOT NULL,
  `record_id` BIGINT UNSIGNED DEFAULT NULL,
  `old_value` JSON DEFAULT NULL,
  `new_value` JSON DEFAULT NULL,
  `ip_address` VARCHAR(45) DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_audit_user_id` (`user_id`),
  KEY `idx_audit_table_record` (`table_name`, `record_id`),
  KEY `idx_audit_created_at` (`created_at`),
  CONSTRAINT `fk_audit_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- NHÓM 2: DANH MỤC, ĐỢT THI & CHÍNH SÁCH (PHÂN HỆ 2)
-- =====================================================================

CREATE TABLE `catalog_birthplaces` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(20) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_birthplaces_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `catalog_ethnicities` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(20) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_ethnicities_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `certificate_types` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(50) NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `level` VARCHAR(50) DEFAULT NULL COMMENT 'VD: B1, B2, C1',
  `exam_fee` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `review_fee` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `recheck_fee` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_cert_types_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `rooms` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `room_code` VARCHAR(50) NOT NULL,
  `building` VARCHAR(100) DEFAULT NULL,
  `capacity` INT UNSIGNED NOT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_rooms_code` (`room_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `exam_batches` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `certificate_type_id` BIGINT UNSIGNED NOT NULL,
  `batch_code` VARCHAR(50) NOT NULL,
  `name` VARCHAR(200) NOT NULL,
  `reg_start_at` DATETIME NOT NULL,
  `reg_end_at` DATETIME NOT NULL,
  `hold_hours` INT UNSIGNED NOT NULL DEFAULT 24 COMMENT 'Số giờ giữ chỗ trước khi tự hủy đơn chưa thanh toán',
  `max_quota` INT UNSIGNED NOT NULL DEFAULT 0,
  `current_quota` INT UNSIGNED NOT NULL DEFAULT 0,
  `status` ENUM('DRAFT', 'OPEN', 'CLOSED', 'FINISHED') NOT NULL DEFAULT 'DRAFT',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_batches_code` (`batch_code`),
  KEY `idx_batches_cert_type` (`certificate_type_id`),
  KEY `idx_batches_status` (`status`),
  CONSTRAINT `fk_batches_cert_type` FOREIGN KEY (`certificate_type_id`) REFERENCES `certificate_types` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `discount_policies` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(50) NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `require_id_regex` VARCHAR(255) DEFAULT NULL COMMENT 'Regex kiểm tra MSSV/MGV',
  `discount_type` ENUM('FIXED', 'PERCENT') NOT NULL DEFAULT 'FIXED',
  `discount_value` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_discounts_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `notification_templates` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `event_code` ENUM('REG_SUCCESS', 'PAID', 'PHOTO_REJECT', 'EXAM_NOTICE', 'REMIND_24H', 'SCORE_READY', 'CERT_READY') NOT NULL,
  `channel` ENUM('EMAIL', 'SMS', 'ZALO') NOT NULL DEFAULT 'EMAIL',
  `subject` VARCHAR(255) DEFAULT NULL,
  `body_template` TEXT NOT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_notif_event_channel` (`event_code`, `channel`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- NHÓM 3: THÍ SINH & ĐĂNG KÝ GIỮ CHỖ (PHÂN HỆ 1 & 3)
-- =====================================================================

CREATE TABLE `candidates` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cccd` VARCHAR(12) NOT NULL,
  `full_name` VARCHAR(150) NOT NULL,
  `dob` DATE NOT NULL,
  `gender` ENUM('MALE', 'FEMALE', 'OTHER') NOT NULL,
  `birthplace_id` BIGINT UNSIGNED DEFAULT NULL,
  `ethnicity_id` BIGINT UNSIGNED DEFAULT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `email` VARCHAR(150) NOT NULL,
  `photo_url` VARCHAR(500) DEFAULT NULL,
  `photo_status` ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
  `photo_reject_reason` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_candidates_cccd` (`cccd`),
  KEY `idx_candidates_birthplace` (`birthplace_id`),
  KEY `idx_candidates_ethnicity` (`ethnicity_id`),
  KEY `idx_candidates_phone` (`phone`),
  CONSTRAINT `fk_candidates_birthplace` FOREIGN KEY (`birthplace_id`) REFERENCES `catalog_birthplaces` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_candidates_ethnicity` FOREIGN KEY (`ethnicity_id`) REFERENCES `catalog_ethnicities` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `registrations` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reg_code` VARCHAR(50) NOT NULL,
  `candidate_id` BIGINT UNSIGNED NOT NULL,
  `batch_id` BIGINT UNSIGNED NOT NULL,
  `discount_id` BIGINT UNSIGNED DEFAULT NULL,
  `reg_type` ENUM('EXAM_ONLY', 'REVIEW_ONLY', 'COMBO') NOT NULL DEFAULT 'EXAM_ONLY',
  `target_group` ENUM('INTERNAL', 'EXTERNAL') NOT NULL DEFAULT 'EXTERNAL',
  `internal_code` VARCHAR(50) DEFAULT NULL COMMENT 'MSSV hoặc MGV nếu là nội bộ',
  `exam_number` VARCHAR(50) DEFAULT NULL COMMENT 'SBD - chỉ cấp sau khi thanh toán thành công',
  `original_fee` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `discount_amount` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `final_fee` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `payment_status` ENUM('UNPAID', 'PENDING_VERIFY', 'PAID', 'EXPIRED', 'REFUNDED') NOT NULL DEFAULT 'UNPAID',
  `hold_expired_at` DATETIME DEFAULT NULL,
  `status` ENUM('ACTIVE', 'CANCELLED', 'DEFERRED') NOT NULL DEFAULT 'ACTIVE',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_registrations_reg_code` (`reg_code`),
  UNIQUE KEY `uk_registrations_exam_number` (`exam_number`),
  KEY `idx_reg_candidate` (`candidate_id`),
  KEY `idx_reg_batch` (`batch_id`),
  KEY `idx_reg_discount` (`discount_id`),
  KEY `idx_reg_payment_hold` (`payment_status`, `hold_expired_at`),
  CONSTRAINT `fk_reg_candidate` FOREIGN KEY (`candidate_id`) REFERENCES `candidates` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_reg_batch` FOREIGN KEY (`batch_id`) REFERENCES `exam_batches` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_reg_discount` FOREIGN KEY (`discount_id`) REFERENCES `discount_policies` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- NHÓM 4: TỔ CHỨC THI, PHÂN CÔNG & ĐIỂM DANH CCCD (PHÂN HỆ 4)
-- =====================================================================

CREATE TABLE `exam_sessions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `batch_id` BIGINT UNSIGNED NOT NULL,
  `session_code` VARCHAR(50) NOT NULL,
  `exam_date` DATE NOT NULL,
  `start_time` TIME NOT NULL,
  `end_time` TIME NOT NULL,
  `max_candidates` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_sessions_batch_code` (`batch_id`, `session_code`),
  CONSTRAINT `fk_sessions_batch` FOREIGN KEY (`batch_id`) REFERENCES `exam_batches` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `exam_room_assignments` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `session_id` BIGINT UNSIGNED NOT NULL,
  `room_id` BIGINT UNSIGNED NOT NULL,
  `room_label` VARCHAR(50) DEFAULT NULL COMMENT 'Tên hiển thị, VD: Phòng thi 01',
  `max_seat` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_exam_room_session_room` (`session_id`, `room_id`),
  KEY `idx_era_room` (`room_id`),
  CONSTRAINT `fk_era_session` FOREIGN KEY (`session_id`) REFERENCES `exam_sessions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_era_room` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `proctor_assignments` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `exam_room_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `role_in_room` ENUM('PROCTOR_1', 'PROCTOR_2', 'TECH') NOT NULL,
  `attendance_confirmed` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_proctor_room_user` (`exam_room_id`, `user_id`),
  KEY `idx_proctor_user` (`user_id`),
  CONSTRAINT `fk_proctor_exam_room` FOREIGN KEY (`exam_room_id`) REFERENCES `exam_room_assignments` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_proctor_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `candidate_allocations` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `registration_id` BIGINT UNSIGNED NOT NULL,
  `exam_room_id` BIGINT UNSIGNED NOT NULL,
  `seat_number` INT UNSIGNED DEFAULT NULL,
  `checkin_status` ENUM('ABSENT', 'PRESENT', 'VIOLATED') NOT NULL DEFAULT 'ABSENT',
  `checkin_method` ENUM('CCCD_SCAN', 'MANUAL') DEFAULT NULL,
  `checkin_at` DATETIME DEFAULT NULL,
  `checked_in_by` BIGINT UNSIGNED DEFAULT NULL,
  `violation_note` VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_alloc_registration` (`registration_id`),
  KEY `idx_alloc_exam_room` (`exam_room_id`),
  KEY `idx_alloc_checked_in_by` (`checked_in_by`),
  CONSTRAINT `fk_alloc_reg` FOREIGN KEY (`registration_id`) REFERENCES `registrations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_alloc_exam_room` FOREIGN KEY (`exam_room_id`) REFERENCES `exam_room_assignments` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_alloc_user` FOREIGN KEY (`checked_in_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `change_requests` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `registration_id` BIGINT UNSIGNED NOT NULL,
  `request_type` ENUM('CHANGE_SESSION', 'DEFER', 'REFUND') NOT NULL,
  `new_batch_id` BIGINT UNSIGNED DEFAULT NULL,
  `reason` TEXT,
  `status` ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
  `processed_by` BIGINT UNSIGNED DEFAULT NULL,
  `processed_at` DATETIME DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_cr_registration` (`registration_id`),
  KEY `idx_cr_new_batch` (`new_batch_id`),
  KEY `idx_cr_processed_by` (`processed_by`),
  CONSTRAINT `fk_cr_reg` FOREIGN KEY (`registration_id`) REFERENCES `registrations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cr_new_batch` FOREIGN KEY (`new_batch_id`) REFERENCES `exam_batches` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_cr_user` FOREIGN KEY (`processed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- NHÓM 5: KẾT QUẢ THI & PHÚC KHẢO (PHÂN HỆ 6)
-- =====================================================================

CREATE TABLE `exam_results` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `registration_id` BIGINT UNSIGNED NOT NULL,
  `score_listening` DECIMAL(5,2) DEFAULT NULL,
  `score_reading` DECIMAL(5,2) DEFAULT NULL,
  `score_writing` DECIMAL(5,2) DEFAULT NULL,
  `score_speaking` DECIMAL(5,2) DEFAULT NULL,
  `total_score` DECIMAL(5,2) DEFAULT NULL,
  `achieved_level` VARCHAR(50) DEFAULT NULL,
  `pass_status` ENUM('PASS', 'FAIL') NOT NULL DEFAULT 'FAIL',
  `is_published` TINYINT(1) NOT NULL DEFAULT 0,
  `published_at` DATETIME DEFAULT NULL,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_results_registration` (`registration_id`),
  KEY `idx_results_pass_status` (`pass_status`),
  CONSTRAINT `fk_results_reg` FOREIGN KEY (`registration_id`) REFERENCES `registrations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `recheck_requests` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `result_id` BIGINT UNSIGNED NOT NULL,
  `recheck_skills` JSON NOT NULL COMMENT 'Mảng kỹ năng phúc khảo, VD: ["LISTENING","WRITING"]',
  `fee_amount` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `payment_status` ENUM('UNPAID', 'PAID') NOT NULL DEFAULT 'UNPAID',
  `old_score_json` JSON DEFAULT NULL,
  `new_score_json` JSON DEFAULT NULL,
  `status` ENUM('PENDING', 'REVIEWING', 'DONE') NOT NULL DEFAULT 'PENDING',
  `processed_by` BIGINT UNSIGNED DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_recheck_result` (`result_id`),
  KEY `idx_recheck_processed_by` (`processed_by`),
  CONSTRAINT `fk_recheck_result` FOREIGN KEY (`result_id`) REFERENCES `exam_results` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_recheck_user` FOREIGN KEY (`processed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- NHÓM 6: THANH TOÁN, ĐỐI SOÁT SAO KÊ & THU – CHI (PHÂN HỆ 5)
-- =====================================================================

CREATE TABLE `payment_transactions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `registration_id` BIGINT UNSIGNED DEFAULT NULL,
  `recheck_id` BIGINT UNSIGNED DEFAULT NULL,
  `tx_code` VARCHAR(100) NOT NULL COMMENT 'Nội dung chuyển khoản định danh từ QR',
  `amount` DECIMAL(12,2) NOT NULL,
  `bill_image_url` VARCHAR(500) DEFAULT NULL,
  `bank_ref_code` VARCHAR(100) DEFAULT NULL,
  `source` ENUM('MANUAL_BILL', 'BANK_EXCEL') NOT NULL DEFAULT 'MANUAL_BILL',
  `status` ENUM('PENDING', 'MATCHED', 'MISMATCH', 'REJECTED') NOT NULL DEFAULT 'PENDING',
  `verified_by` BIGINT UNSIGNED DEFAULT NULL,
  `verified_at` DATETIME DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_tx_code` (`tx_code`),
  KEY `idx_tx_registration` (`registration_id`),
  KEY `idx_tx_recheck` (`recheck_id`),
  KEY `idx_tx_status` (`status`),
  KEY `idx_tx_verified_by` (`verified_by`),
  CONSTRAINT `fk_tx_reg` FOREIGN KEY (`registration_id`) REFERENCES `registrations` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_tx_recheck` FOREIGN KEY (`recheck_id`) REFERENCES `recheck_requests` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_tx_user` FOREIGN KEY (`verified_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `bank_statement_imports` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `file_name` VARCHAR(255) NOT NULL,
  `total_rows` INT UNSIGNED NOT NULL DEFAULT 0,
  `matched_rows` INT UNSIGNED NOT NULL DEFAULT 0,
  `mismatched_rows` INT UNSIGNED NOT NULL DEFAULT 0,
  `imported_by` BIGINT UNSIGNED NOT NULL,
  `imported_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_bsi_imported_by` (`imported_by`),
  CONSTRAINT `fk_bsi_user` FOREIGN KEY (`imported_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `payouts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `batch_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED DEFAULT NULL COMMENT 'Cán bộ nhận thù lao coi/chấm thi',
  `registration_id` BIGINT UNSIGNED DEFAULT NULL COMMENT 'Thí sinh nhận hoàn lệ phí',
  `payout_type` ENUM('REFUND', 'PROCTOR_FEE', 'GRADING_FEE') NOT NULL,
  `quantity` INT UNSIGNED NOT NULL DEFAULT 1 COMMENT 'Số ca coi thi hoặc số bài chấm',
  `unit_rate` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `total_amount` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `status` ENUM('DRAFT', 'PAID') NOT NULL DEFAULT 'DRAFT',
  `paid_at` DATETIME DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_payouts_batch` (`batch_id`),
  KEY `idx_payouts_user` (`user_id`),
  KEY `idx_payouts_reg` (`registration_id`),
  CONSTRAINT `fk_payouts_batch` FOREIGN KEY (`batch_id`) REFERENCES `exam_batches` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_payouts_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_payouts_reg` FOREIGN KEY (`registration_id`) REFERENCES `registrations` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- NHÓM 7: CẤP PHÁT & VÒNG ĐỜI CHỨNG CHỈ (PHÂN HỆ 7)
-- =====================================================================

CREATE TABLE `certificate_blanks` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `certificate_type_id` BIGINT UNSIGNED NOT NULL,
  `blank_serial` VARCHAR(100) NOT NULL COMMENT 'Số hiệu phôi chứng chỉ',
  `batch_import_name` VARCHAR(150) DEFAULT NULL,
  `status` ENUM('AVAILABLE', 'PRINTED', 'DAMAGED') NOT NULL DEFAULT 'AVAILABLE',
  `damage_reason` VARCHAR(255) DEFAULT NULL,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_blanks_serial` (`blank_serial`),
  KEY `idx_blanks_cert_type` (`certificate_type_id`),
  KEY `idx_blanks_status` (`status`),
  CONSTRAINT `fk_blanks_cert_type` FOREIGN KEY (`certificate_type_id`) REFERENCES `certificate_types` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `certificates` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `registration_id` BIGINT UNSIGNED NOT NULL,
  `blank_id` BIGINT UNSIGNED NOT NULL,
  `cert_number` VARCHAR(100) NOT NULL COMMENT 'Số vào sổ cấp chứng chỉ',
  `qr_verify_token` VARCHAR(128) NOT NULL COMMENT 'Token nhúng vào mã QR chống giả',
  `issue_date` DATE NOT NULL,
  `delivery_status` ENUM('NOT_DELIVERED', 'DIRECT_PICKUP', 'POSTAL') NOT NULL DEFAULT 'NOT_DELIVERED',
  `receiver_name` VARCHAR(150) DEFAULT NULL,
  `delivered_at` DATETIME DEFAULT NULL,
  `tracking_code` VARCHAR(100) DEFAULT NULL COMMENT 'Mã vận đơn bưu điện',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_certs_registration` (`registration_id`),
  UNIQUE KEY `uk_certs_blank` (`blank_id`),
  UNIQUE KEY `uk_certs_number` (`cert_number`),
  UNIQUE KEY `uk_certs_qr_token` (`qr_verify_token`),
  CONSTRAINT `fk_certs_reg` FOREIGN KEY (`registration_id`) REFERENCES `registrations` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_certs_blank` FOREIGN KEY (`blank_id`) REFERENCES `certificate_blanks` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;