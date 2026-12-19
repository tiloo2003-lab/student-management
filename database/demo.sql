-- Student Management | Synthetic teaching data | 2026-12-18
-- Import once into a NEW, EMPTY local database. See database/README.md.
-- Never apply to an existing installation. Keep foreign key checks enabled.
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('admin','teacher','student') NOT NULL DEFAULT 'student',
  `phone` varchar(20) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  KEY `users_role_index` (`role`)
) ENGINE=InnoDB AUTO_INCREMENT=110 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `departments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `departments_code_unique` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `teachers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `department_id` bigint(20) unsigned NOT NULL,
  `teacher_code` varchar(20) NOT NULL,
  `degree` varchar(50) DEFAULT NULL,
  `specialization` varchar(150) DEFAULT NULL,
  `hired_date` date DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `teachers_user_unique` (`user_id`),
  UNIQUE KEY `teachers_code_unique` (`teacher_code`),
  KEY `fk_teachers_department` (`department_id`),
  CONSTRAINT `fk_teachers_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`),
  CONSTRAINT `fk_teachers_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `classes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `department_id` bigint(20) unsigned NOT NULL,
  `homeroom_teacher_id` bigint(20) unsigned DEFAULT NULL,
  `academic_year` varchar(20) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `classes_code_unique` (`code`),
  KEY `fk_classes_department` (`department_id`),
  KEY `fk_classes_homeroom` (`homeroom_teacher_id`),
  CONSTRAINT `fk_classes_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`),
  CONSTRAINT `fk_classes_homeroom` FOREIGN KEY (`homeroom_teacher_id`) REFERENCES `teachers` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `students` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `class_id` bigint(20) unsigned NOT NULL,
  `student_code` varchar(20) NOT NULL,
  `date_of_birth` date DEFAULT NULL,
  `gender` enum('male','female','other') NOT NULL DEFAULT 'male',
  `address` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `students_user_unique` (`user_id`),
  UNIQUE KEY `students_code_unique` (`student_code`),
  KEY `fk_students_class` (`class_id`),
  CONSTRAINT `fk_students_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `fk_students_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=80 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `subjects` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(150) NOT NULL,
  `credits` tinyint(3) unsigned NOT NULL DEFAULT 3,
  `department_id` bigint(20) unsigned NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `subjects_code_unique` (`code`),
  KEY `fk_subjects_department` (`department_id`),
  CONSTRAINT `fk_subjects_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `semesters` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  `academic_year` varchar(20) NOT NULL,
  `term` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `is_current` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `semesters_year_term_unique` (`academic_year`,`term`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `courses` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `subject_id` bigint(20) unsigned NOT NULL,
  `teacher_id` bigint(20) unsigned NOT NULL,
  `semester_id` bigint(20) unsigned NOT NULL,
  `room` varchar(30) DEFAULT NULL,
  `day_of_week` tinyint(3) unsigned DEFAULT NULL COMMENT '2=Monday ... 7=Saturday, 8=Sunday',
  `start_period` tinyint(3) unsigned DEFAULT NULL,
  `end_period` tinyint(3) unsigned DEFAULT NULL,
  `max_students` smallint(5) unsigned NOT NULL DEFAULT 50,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `courses_code_unique` (`code`),
  KEY `fk_courses_subject` (`subject_id`),
  KEY `fk_courses_teacher` (`teacher_id`),
  KEY `fk_courses_semester` (`semester_id`),
  CONSTRAINT `fk_courses_semester` FOREIGN KEY (`semester_id`) REFERENCES `semesters` (`id`),
  CONSTRAINT `fk_courses_subject` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`),
  CONSTRAINT `fk_courses_teacher` FOREIGN KEY (`teacher_id`) REFERENCES `teachers` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `enrollments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` bigint(20) unsigned NOT NULL,
  `course_id` bigint(20) unsigned NOT NULL,
  `enrolled_at` date DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `credits_at_enrollment` tinyint(3) unsigned DEFAULT NULL,
  `class_id_at_enrollment` bigint(20) unsigned DEFAULT NULL,
  `class_code_at_enrollment` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `enrollments_student_course_unique` (`student_id`,`course_id`),
  KEY `fk_enrollments_course` (`course_id`),
  KEY `enrollments_class_id_at_enrollment_index` (`class_id_at_enrollment`),
  CONSTRAINT `fk_enrollments_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_enrollments_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=225 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `grades` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `enrollment_id` bigint(20) unsigned NOT NULL,
  `midterm` decimal(4,2) DEFAULT NULL,
  `final` decimal(4,2) DEFAULT NULL,
  `total` decimal(4,2) DEFAULT NULL,
  `letter` varchar(2) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `version` int(10) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `grades_enrollment_unique` (`enrollment_id`),
  CONSTRAINT `fk_grades_enrollment` FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=225 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `attendances` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `course_id` bigint(20) unsigned NOT NULL,
  `student_id` bigint(20) unsigned NOT NULL,
  `date` date NOT NULL,
  `status` enum('present','absent','late','excused') NOT NULL DEFAULT 'present',
  `note` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `version` int(10) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `attendances_unique` (`course_id`,`student_id`,`date`),
  KEY `fk_attendances_student` (`student_id`),
  CONSTRAINT `fk_attendances_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_attendances_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1398 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `activity_log` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `actor_id` bigint(20) unsigned DEFAULT NULL,
  `actor` varchar(120) NOT NULL,
  `action` varchar(120) NOT NULL,
  `course_id` bigint(20) unsigned DEFAULT NULL,
  `enrollment_id` bigint(20) unsigned DEFAULT NULL,
  `student_code` varchar(50) DEFAULT NULL,
  `session_date` date DEFAULT NULL,
  `changes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`changes`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `activity_log_course_id_id_index` (`course_id`,`id`),
  KEY `activity_log_action_id_index` (`action`,`id`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `categories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `slug` varchar(120) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `categories_slug_unique` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `posts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL,
  `description` varchar(500) NOT NULL,
  `content` longtext DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `author_id` bigint(20) unsigned NOT NULL,
  `category_id` bigint(20) unsigned DEFAULT NULL,
  `likes_count` int(10) unsigned NOT NULL DEFAULT 0,
  `views_count` int(10) unsigned NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `posts_likes_index` (`likes_count`),
  KEY `posts_views_index` (`views_count`),
  KEY `posts_created_index` (`created_at`),
  KEY `posts_category_index` (`category_id`),
  KEY `fk_posts_author` (`author_id`),
  CONSTRAINT `fk_posts_author` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_posts_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `post_likes` (
  `user_id` bigint(20) unsigned NOT NULL,
  `post_id` bigint(20) unsigned NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`user_id`,`post_id`),
  KEY `post_likes_post_id_foreign` (`post_id`),
  CONSTRAINT `post_likes_post_id_foreign` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `post_likes_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `comments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `post_id` bigint(20) unsigned NOT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `name` varchar(100) NOT NULL,
  `content` varchar(1000) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `comments_post_index` (`post_id`),
  KEY `comments_user_index` (`user_id`),
  CONSTRAINT `fk_comments_post` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_comments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `announcements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL,
  `content` text NOT NULL,
  `author_id` bigint(20) unsigned NOT NULL,
  `target_role` enum('all','teacher','student') NOT NULL DEFAULT 'all',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_announcements_author` (`author_id`),
  CONSTRAINT `fk_announcements_author` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `contact_messages` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `subject` varchar(200) NOT NULL,
  `message` text NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `password_reset_tokens` (
  `email` varchar(150) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) unsigned NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB AUTO_INCREMENT=162 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;
INSERT INTO `users` VALUES (1,'Administrator 1','admin1@school.test','$2y$10$JoLZQoOQpm7ioCKDQc.8b.6W7nt8tEW08RRm8SY3cpr4sj8q230pu','admin',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (2,'Administrator 2','admin2@school.test','$2y$10$q/rN16SGpRhNU.UDlIqeu.SCmZagFkfH.xHDIXCIW6b6HcpgCJEVq','admin',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (3,'Administrator 3','admin3@school.test','$2y$10$bifNvNiOjnXOSbTnlBRvVezX9YNkQJ2a4OCazO8qSNHxG8ec6tHvq','admin',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (4,'Administrator 4','admin4@school.test','$2y$10$ZO1JUkIucdeL6OFuYxsBH.iwxq7nDm8TUyjiJE2t6wBdGjtvNoMXq','admin',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (5,'Administrator 5','admin5@school.test','$2y$10$lZV0iYHvZDpz4YKnlCIZT./3bNMYHs5Hb53t/udO9UBo/ewpOKnGO','admin',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (6,'Ngo Van Hung','gv001@school.test','$2y$10$iVvCxpMOCq508MyFV2L9Jumaar9om1.XX0wdRFLoB8M5EnKCVkiUi','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (7,'Phan Thanh Linh','gv002@school.test','$2y$10$i.LJ/iBkmlcmTk2kRyc5.eLkQKMyEjhVxJowoKVe7zjWkR0.kpXAK','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (8,'Hoang Quang Viet','gv003@school.test','$2y$10$Gxlr9k0JR3PP.FFYoLl/oetTl/P1/Iw3eRqWLkDr17nJzFMSAPySa','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (9,'Tran Bao Hoa','gv004@school.test','$2y$10$YHMTKXHqyzAOsZi.8dO86.fs9/STEhWO7ERW1y52TLJ7ZyT0Mv8G2','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (10,'Ly Thanh Trung','gv005@school.test','$2y$10$mlt1d0YyRLfI0HMHFqJwnuU5p6oOCV24tg.6.ZG5LFXL6gcJhwJxy','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (11,'Pham Van Son','gv006@school.test','$2y$10$/8IHCoFoQlHUcUA/yrm7s.mJBFK4l9ZzpVdSO8rQVzH.mLH3tP2hm','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (12,'Pham Bao Chau','gv007@school.test','$2y$10$CUKytuGCOWE8tnCLUcFwh.zL/0HGEAL6wCemd0DRyoaI5NBTj3wPG','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (13,'Huynh Quoc Trung','gv008@school.test','$2y$10$IYHjBdYkWO/SRLeu57Gvd.1oTllciSep3VGeKV9opO6mevwVGs0HO','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (14,'Do Dieu Uyen','gv009@school.test','$2y$10$0Wmxhq2uhymeRZxCgobKkOHWeDeuuMMi2Pb/e18LrmYM6SoPAWrwO','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-11-04 10:10:06');
INSERT INTO `users` VALUES (15,'Nguyen Dieu Hoa','gv010@school.test','$2y$10$CfjXhkhmUla2tU0kHHItge4TGuRUH4LJHRMjYVqKTcvNyGJ/jb4YK','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (16,'Duong Van Khang','gv011@school.test','$2y$10$0DVtmMc7LsLszGB/sUeJV.NWV20ncUmGl8N5iPe8bg7NtROs3EPbe','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (17,'Pham Mai Huong','gv012@school.test','$2y$10$BxybcXIV6mFavpyfzLQdCen95UpDiLp7UIuACgDsZIu/ICEzm7PKm','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-11-04 10:28:08');
INSERT INTO `users` VALUES (18,'Ho Huu Vinh','gv013@school.test','$2y$10$6Lo0N91tu5YqyEUNtzzGAeOkI0Prd3kfJOTfAog1C3kkj3kJkDFzm','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (19,'Ngo Thanh Binh','gv014@school.test','$2y$10$Igy0950L0hTpaA9yNwa9LOiIefeQ4eYjap6bdTklXUXO6/K1KOl1i','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (20,'Vo Thanh Dung','gv015@school.test','$2y$10$2Dzl5zcQBSAsslRX9ZogQOaUo8/o8TZdsAUajsnqcPZGs1NKVnwSO','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (21,'Ho Khanh My','gv016@school.test','$2y$10$98aLUbLFHey5jqZxqfCYdOsb0MdJECqqKmMKBtbKmCUdWbc5P3Bd.','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-11-04 10:50:02');
INSERT INTO `users` VALUES (22,'Vo Van Huy','gv017@school.test','$2y$10$VWm0IIyGYNLEh8p9rD9pyOxrN2VSDRY.UZUmBvpTKZL3ynvBt.w6K','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-11-04 10:08:40');
INSERT INTO `users` VALUES (23,'Bui Huu Thang','gv018@school.test','$2y$10$gd29VMn1bBEostUMJqFd5uHPE6yAwZnF8iHc11kidZZbYE.FOZeD2','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-11-04 10:44:21');
INSERT INTO `users` VALUES (24,'Huynh Thanh Chau','gv019@school.test','$2y$10$jijYKsY4xyXQGSSIQZ6uh.IsaH5XkigP6P8Q1vL/Y8jW8tMdXM7IW','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (25,'Vo Thu Ha','gv020@school.test','$2y$10$4h1vJxfvdvf4HPY9Y1Q25u5ojpjc9mVgnrA0yH8oKyfxMKg7CCMim','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (26,'Le Van Lam','gv021@school.test','$2y$10$MuM20X/aekBfKm3ZPRODuODfjQZbU8ITHW8GVEyTm5yPwslnOkW4C','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (27,'Ly Ngoc Linh','gv022@school.test','$2y$10$HYqgGGYZoZtuL29T5Yk.oeoXoHhfjA/DAvwxHAtbUmBD3KYi08Fsq','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-11-04 10:29:02');
INSERT INTO `users` VALUES (28,'Pham Ngoc Oanh','gv023@school.test','$2y$10$V/bfSG4miDvR96WC6b9lueONwKEsE6EjG/kvpBhG0RJaTYwUjffFS','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-11-04 10:44:37');
INSERT INTO `users` VALUES (29,'Dang Bao Thao','gv024@school.test','$2y$10$YjmXHrxynUMcFsFQa0cu4OIY6j7URncoplVeDLQeS0GQ0FaAQpbs.','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (30,'Duong Gia Son','gv025@school.test','$2y$10$VENx7VqHK9L8ANK66.KFHOALvuHqJlE3xQg121tEYy7Ty60r2Thke','teacher',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-28 07:07:57');
INSERT INTO `users` VALUES (31,'Pham Thu Quynh','sv0001@school.test','$2y$10$UgOqnu..Zk8akt67wOsqdeyDLbbxxAxzTkrXTv8i34SF1rZLL/Ma6','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (32,'Ngo Thanh Tai','sv0002@school.test','$2y$10$JewrFWE.t28T9p1dBOMuVuxwF4TQG8ZkqyXmXsNBwx94ZvR/Z25he','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (33,'Do Khanh Dung','sv0003@school.test','$2y$10$LLyea.y9t9GlyTScnLGn/.FJKFI.fK/sQ1ljyG0DYV81Lt39DODUq','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (34,'Vo Quang Long','sv0004@school.test','$2y$10$QK9AFDEJUBjJjz5fVGDxbuaINK4Jhi8DwAdTq51NXGjx.qvsMC8L2','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (35,'Duong Thi Ngan','sv0005@school.test','$2y$10$ApP9BJXF9FB4KGWJowALjO9DYxZUYYAGrpRdwnHGQ.lXlwRWt8MvK','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (36,'Phan Thanh Khoa','sv0006@school.test','$2y$10$Hh4jqdKS0Ue8.XbGI1Ua6eM09BzCm8AIwmAIVvJyVL6I7.v2oAfSW','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (37,'Pham Thi Linh','sv0007@school.test','$2y$10$bFWdWN86KX7YFrdsRVtuFeaxfjGbRBPl2CYdeBALCtEjMLjhzvXt.','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (38,'Le Khanh Nhi','sv0008@school.test','$2y$10$OMKeecDXtsqTcT3/hIicCen1yjmxVog9SJyanrK3VQdXtMmEW/iQe','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (39,'Phan Van Son','sv0009@school.test','$2y$10$9y8A7veDlniS40F./vlhzuHmIz7UsNi/sCWDx2pQOzo.P2Sd9j4D.','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (40,'Huynh Minh Hieu','sv0010@school.test','$2y$10$HZytmHoKCwLl0MePFX34buQ4z17nLJDcOZ.b2oMHDw22MXVCRa20W','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (41,'Huynh Quang Huy','sv0011@school.test','$2y$10$SL9CyRkUBKjhM/tV0HLCKu.QQo7ZfAr1Dbt5BQzBEO4Qds94I7kXy','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (42,'Pham Thanh Khoa','sv0012@school.test','$2y$10$okJV1Mj1i/pNV8gv.vpLs.51VX7fSYf4cwlQJiceyutHRMHiB8CU.','student',NULL,'inactive',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (43,'Ngo Duc Huy','sv0013@school.test','$2y$10$pCDjcOC0ll6H0HG/F.Ce4OHHgsZK5DrqKsFz8KYaEFn2TaQ6veC4u','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (44,'Ngo Mai Hang','sv0014@school.test','$2y$10$f1.hvTHlBwKQ0QMbF1y6tepfNfRGOjFcLKxncFUy3UIAHQAU0IgKW','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (45,'Huynh Thu Thao','sv0015@school.test','$2y$10$PyK/2PkD2ymhlV9wjv5j2u5ktfX/SPtgylV1k4admpTKCKcQkRw5O','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (46,'Huynh Mai My','sv0016@school.test','$2y$10$RNtaazZXBsd4e5WYXrZ0YO1asLM7Zb2wHi5i153kECsZ4U8vESzyy','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (47,'Do Anh Hieu','sv0017@school.test','$2y$10$blDRlQ.g/LORjmbX4NSI2eITCtVVIHD5yCvh/yW7hJle.7YnWpJ.C','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (48,'Duong Mai Hoa','sv0018@school.test','$2y$10$/G7XSvYlaVj7l7S3XmjUVeT0jubTdnWleMud8S0RQ21Bv5bDOirWK','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (49,'Vu Duc Khoa','sv0019@school.test','$2y$10$zudFXqXeANRF4FbeO7E6Xu2mdHMCl5UAcWDl57DidJP3n5Ml6va62','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (50,'Huynh Duc Hung','sv0020@school.test','$2y$10$wOl0C6BysSYrL2HVQCQHkec0gVqp9znvyYLkW0z6Zt8WQp7vLw8dy','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (51,'Nguyen Bao Yen','sv0021@school.test','$2y$10$JuITGyf5HFw/wbziuvACgOM4YyUnjsYONaD4metewTLN8TOeQPtVq','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (52,'Pham Tuan Viet','sv0022@school.test','$2y$10$dRq6dJbyWMg4cSkJyI858.iyHsEg8e.jgfUerTopINar1Bw6OlTQW','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (53,'Dang Quang Nghia','sv0023@school.test','$2y$10$IpiHD5afjfZ3PaDMz5tVFeN5XxoneG5x0Kl1Spf9.F08FMNNsJUU2','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (54,'Hoang Mai Lan','sv0024@school.test','$2y$10$xCx/THEIJ4MCgEmM56nh6.vfyr7abPFKj0wldnlLI508rjuL6mwP2','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (55,'Huynh Huu Phuc','sv0025@school.test','$2y$10$1VPhSraVWejXf/nyT2zyke4HauBz8yXrQN4oQbB/R7vTAgUnOWxFS','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (56,'Tran Duc Vinh','sv0026@school.test','$2y$10$ProVxvuNXbSWgDTwIzdiYenDAv0MpzV.UM7E1.4JBvWU1b4/Pzy8u','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (57,'Vo Minh Khoa','sv0027@school.test','$2y$10$V2FvwuJ.wzILU3nQ.0fdqeoUBppm0JnsPprcrmM/fQr4YbFbHqDhG','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (58,'Hoang Anh Dat','sv0028@school.test','$2y$10$F4fQUMaC2EkmUE6MbSeStudVmLorDicxoUyUtZ//TjEbUD5P4TUWK','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (59,'Tran Tuan Hung','sv0029@school.test','$2y$10$/PHug9uTLbKwqa96G3uKXOcxMpC7RbMzq4cZpL8fw9BsxK3DSr.ZO','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (60,'Hoang Mai Lan','sv0030@school.test','$2y$10$B4jTw2EcKs1ck7lnBI9VruJiDCXQk4AdAVdasUOICE9BUY9TC1VbO','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (61,'Tran Thu Nhi','sv0031@school.test','$2y$10$p72o23BBwTzk8NQO/IyNL.VQFd7B0w4m2A28sCHAP7qV/h0U3sgkS','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (62,'Dang Quang Cuong','sv0032@school.test','$2y$10$x6JjDPe.BVOrSprpEGT89ulso16rgNggMtrg/XtDZd0UElzBbmnXe','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (63,'Phan Huu Trung','sv0033@school.test','$2y$10$NmXkxHXpBfzKnsGltH/gmecNpkKhhXJFMk0xWXYOAE4KFs7MJIn3W','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (64,'Phan Quoc Khoa','sv0034@school.test','$2y$10$WxkAL/9lkPx.VdpZ80l2WucE4FXRpTBPL9bjMtFFOsPklwJM76UoW','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (65,'Vo Ngoc Thao','sv0035@school.test','$2y$10$nxndRmNhNkX4h0EfThFF9eKoYxaTEG9CZy7wxazqq.l42OgboWlAi','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (66,'Nguyen Quoc Tai','sv0036@school.test','$2y$10$MUEZWbz3JTZt4ELvHvCw8O83B97o.zcAgWDiLtVELNzoQfoaf1Ma.','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (67,'Tran Thu Loan','sv0037@school.test','$2y$10$EfO7NIJt4YJIgnsrbTqJZOvYSVlyheoqezIVWflAbwy6Rzv3jNErm','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (68,'Tran Khanh My','sv0038@school.test','$2y$10$fkNk7V5Ebndl/pji8zfPTeBGiP1H2mtggZCiODSyE72sKQrl5UP3S','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (69,'Phan Van Khang','sv0039@school.test','$2y$10$Tn.iT/N5WtejzzzGAXcsweF2a3FiCj13jibNBnhfdm5nEsKi15BYm','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (70,'Huynh Thanh Loan','sv0040@school.test','$2y$10$5GBcb/XbAA7Tp5xSpXFEi.Ms4P9tanNJ0zvuxQc5Sf9H/tcYEOl16','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (71,'Do Thanh Trung','sv0041@school.test','$2y$10$sdJp.gBy5HeE3dQkSFa.g.jm/N7LOk.W8VGdpsg4rSsRtP2FzPOF6','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (72,'Bui Dieu Giang','sv0042@school.test','$2y$10$.uTj3DJZepcr7MK0adkXA.YG0AE2oWkd183ukneuMBlkO1bu8Aslm','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (73,'Do Bao Ngan','sv0043@school.test','$2y$10$Wsyg4Yjwa7WSK/VrLAlCD.q4XPoG0onr86AMe38D.9oh/mfxuyG.O','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (74,'Nguyen Gia Huy','sv0044@school.test','$2y$10$VGtCmv7ycrauk7ZWHTLaZOvKrSXufozWDnz5qM6d8yiiCPll4jOdq','student',NULL,'inactive',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (75,'Do Anh Viet','sv0045@school.test','$2y$10$ZIVm0Gw19wjQDPX4vuLuROXchxSjk6vWReu1ex0SZGo2BpAkqUWIC','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (76,'Vu Mai Ngan','sv0046@school.test','$2y$10$d/zGxia7vzsF1/.yIUqdr.sPC0vgPuZjgAL.i8dLW9d8Bn45SjSBy','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (77,'Tran Khanh Nhi','sv0047@school.test','$2y$10$RJ4sYb7fiMlf/VmcAtaYjOC4aIt6WXmLk84jw5e05R5fYOzJUQ/Ga','student',NULL,'inactive',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (78,'Ngo Thi Hoa','sv0048@school.test','$2y$10$.9J2zsrpVgh4HTZZ9l/.MOB8c.GnPWg3khn66bboBaQKXLcCmCWdS','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (79,'Dang Tuan Thang','sv0049@school.test','$2y$10$88lJiC8YpLES/K2Xd1ETlefUeb1mQd41EDbPOR/jkcedVfl/Nzy/y','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (80,'Dang Thanh Dat','sv0050@school.test','$2y$10$ZbBaUbVnUXCmiwTJy81epu09LO18qWyW70uX5jBBQRSOPLtSvwV1i','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (81,'Vu Mai Linh','sv0051@school.test','$2y$10$q5tYHy0iivIYL8dD0tNqien4Bhel5.OQECDSxUtp1jI3jECOcOETm','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (82,'Le Hong Hoa','sv0052@school.test','$2y$10$GXa6TzegP8RYjljiqviByeikm29zqnUrN/YIrsXeWw.WGsqEAmG5i','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (83,'Pham Huu Nam','sv0053@school.test','$2y$10$v4ZFwVSeHlsdVXZ9lCV/QOdXzy1jgUJK/Pu8Todt9s/P1.W4X/T..','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (84,'Le Thi Loan','sv0054@school.test','$2y$10$BDgAtMwqa82Dd8ugmSUZ4ernE7cn.QCO2iUyrATVWuFSwiNAeYujy','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (85,'Nguyen Huu Binh','sv0055@school.test','$2y$10$70IH/VPUQx/qOCDi2AU43eXp3Zl8Yb328xlbxsAjYvGYVg8zdggKG','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (86,'Hoang Gia Vinh','sv0056@school.test','$2y$10$grf0xHdki.npYx2X8meBCu.TUOwVmKKPson0b3vF.gbm4pStRUaYO','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (87,'Nguyen Quoc Binh','sv0057@school.test','$2y$10$tc8YyiDtUV/qf8x0NxKys.g2F/AndB.TFvl9Br.64.vNfd83qXpr2','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (88,'Huynh Duc Khang','sv0058@school.test','$2y$10$WigpRo/fpwW9/BJzJ7besetZyUEGPClIOddAQ0iiEoywEHD2wd/ge','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (89,'Duong Van Nam','sv0059@school.test','$2y$10$Uf2GZcmbraJMoFO9wLGcbeU7Y626lYqfu7B/5cjRmd1EkYlvagENm','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (90,'Huynh Thi Uyen','sv0060@school.test','$2y$10$0LPYe2br6xBasyhdopwpWOXPUtX1.QJSV2/nd0GrRZFNnsnUUpI7K','student',NULL,'active',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `users` VALUES (91,'Demo student 91','sample.user91@school.test','$2y$10$6Zcj8IrgviDxpx.x2n7DO.A0oGGj0lVBOLoNm0xG4cDoXrmNMz1fG','student',NULL,'active',NULL,'2026-10-28 07:05:23','2026-10-28 07:12:31');
INSERT INTO `users` VALUES (104,'An Nguyen (Demo)','demo.learner1@school.test','$2y$10$/kBkzlTILs5YFu9y5uqeb.IEIygXkJijIacYlBGe1e4C8tNwzf4s.','student',NULL,'active',NULL,'2026-11-17 03:10:05','2026-11-17 03:10:05');
INSERT INTO `users` VALUES (105,'Binh Tran (Demo)','demo.learner2@school.test','$2y$10$PRI41CqJDTsAAs0z3..C4.RktHrgj6opAYm.9dDSI7S.GVe0nnOwq','student',NULL,'active',NULL,'2026-11-17 03:10:05','2026-11-17 03:10:05');
INSERT INTO `users` VALUES (106,'Chi Le (Demo)','demo.learner3@school.test','$2y$10$2Kmng.jSiSrM2xIQBex3TeeSyLWcVDw3dgUpDGoY9C7YSbCDjIgKu','student',NULL,'active',NULL,'2026-11-17 03:10:06','2026-11-17 03:10:06');
INSERT INTO `users` VALUES (107,'Dung Pham (Demo)','demo.learner4@school.test','$2y$10$SH5incTPe80CyuVzAE99g.5pDCcgpagz8D8QqJ218BskCIJuME/GC','student',NULL,'active',NULL,'2026-11-17 03:10:06','2026-11-17 03:10:06');
INSERT INTO `users` VALUES (108,'Ha Vu (Demo)','demo.learner5@school.test','$2y$10$pLse9NPMfA7VSh5IUbdTGu3ACIJ59nssj3YzO2Mhb6EvfG2TOfr.O','student',NULL,'active',NULL,'2026-11-17 03:10:06','2026-11-17 03:10:06');
INSERT INTO `users` VALUES (109,'Minh Do (Demo)','demo.learner6@school.test','$2y$10$t89aLtaAMwAaGLG1td/zD.d1BH8WJxqABqheKi.2PccnU8w7IJnYK','student',NULL,'active',NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `departments` VALUES (1,'CNTT','Department of Information Technology','Overview of the Department of Information Technology.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (2,'KT','Department of Economics','Overview of the Department of Economics.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (3,'NN','Department of Foreign Languages','Overview of the Department of Foreign Languages.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (4,'DDT','Department of Electrical and Electronics Engineering','Overview of the Department of Electrical and Electronics Engineering.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (5,'CK','Department of Mechanical Engineering','Overview of the Department of Mechanical Engineering.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (6,'XD','Department of Civil Engineering','Overview of the Department of Civil Engineering.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (7,'YD','Department of Medicine and Pharmacy','Overview of the Department of Medicine and Pharmacy.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (8,'LUAT','Department of Law','Overview of the Department of Law.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (9,'SP','Department of Education','Overview of the Department of Education.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (10,'DL','Department of Tourism','Overview of the Department of Tourism.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (11,'QTKD','Department of Business Administration','Overview of the Department of Business Administration.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (12,'KETOAN','Department of Accounting and Auditing','Overview of the Department of Accounting and Auditing.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (13,'MKT','Department of Marketing','Overview of the Department of Marketing.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (14,'MT','Department of Environment','Overview of the Department of Environment.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (15,'HOA','Department of Chemistry','Overview of the Department of Chemistry.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (16,'TOAN','Department of Applied Mathematics','Overview of the Department of Applied Mathematics.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (17,'LY','Department of Physics','Overview of the Department of Physics.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (18,'TT','Department of Communications','Overview of the Department of Communications.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (19,'TKDH','Department of Graphic Design','Overview of the Department of Graphic Design.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `departments` VALUES (20,'LOG','Department of Logistics','Overview of the Department of Logistics.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (1,6,1,'GV001','Master','Specialist in Information Technology','2010-01-13','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (2,7,2,'GV002','Associate Professor','Specialist in Economics','2020-09-28','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (3,8,3,'GV003','PhD','Specialist in Foreign Languages','2019-08-05','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (4,9,4,'GV004','Master','Specialist in Electrical and Electronics Engineering','2006-02-01','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (5,10,5,'GV005','PhD','Specialist in Mechanical Engineering','2013-06-25','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (6,11,6,'GV006','PhD','Specialist in Civil Engineering','2011-10-20','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (7,12,7,'GV007','Associate Professor','Specialist in Medicine and Pharmacy','2020-07-21','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (8,13,8,'GV008','PhD','Specialist in Law','2014-08-06','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (9,14,9,'GV009','PhD','Specialist in Education','2009-05-02','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (10,15,10,'GV010','PhD','Specialist in Tourism','2021-11-20','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (11,16,11,'GV011','Master','Specialist in Business Administration','2022-09-05','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (12,17,12,'GV012','Associate Professor','Specialist in Accounting and Auditing','2020-10-03','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (13,18,13,'GV013','Master','Specialist in Marketing','2008-06-18','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (14,19,14,'GV014','Bachelor','Specialist in Environmental Science','2008-02-28','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (15,20,15,'GV015','Associate Professor','Specialist in Chemistry','2005-07-17','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (16,21,16,'GV016','Master','Specialist in Applied Mathematics','2005-01-17','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (17,22,17,'GV017','Master','Specialist in Physics','2010-10-09','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (18,23,18,'GV018','Master','Specialist in Communications','2008-07-01','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (19,24,19,'GV019','Associate Professor','Specialist in Graphic Design','2010-09-16','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (20,25,20,'GV020','Associate Professor','Specialist in Logistics','2016-04-01','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (21,26,17,'GV021','PhD','Specialist in Physics','2005-09-17','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (22,27,18,'GV022','PhD','Specialist in Communications','2019-05-12','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (23,28,4,'GV023','Bachelor','Specialist in Electrical and Electronics Engineering','2021-02-14','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (24,29,8,'GV024','PhD','Specialist in Law','2007-01-09','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `teachers` VALUES (25,30,2,'GV025','PhD','Specialist in Economics','2008-12-18','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (1,'CNTT21A','Class CNTT21A',1,1,'2021-2025','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (2,'KT22A','Class KT22A',2,2,'2022-2026','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (3,'NN23A','Class NN23A',3,3,'2023-2027','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (4,'DDT24A','Class DDT24A',4,4,'2024-2028','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (5,'CK21A','Class CK21A',5,5,'2021-2025','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (6,'XD22A','Class XD22A',6,6,'2022-2026','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (7,'YD23A','Class YD23A',7,7,'2023-2027','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (8,'LUAT24A','Class LUAT24A',8,8,'2024-2028','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (9,'SP21A','Class SP21A',9,9,'2021-2025','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (10,'DL22A','Class DL22A',10,10,'2022-2026','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (11,'QTKD23A','Class QTKD23A',11,11,'2023-2027','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (12,'KETOAN24A','Class KETOAN24A',12,12,'2024-2028','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (13,'MKT21A','Class MKT21A',13,13,'2021-2025','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (14,'MT22A','Class MT22A',14,14,'2022-2026','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (15,'HOA23A','Class HOA23A',15,15,'2023-2027','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (16,'TOAN24A','Class TOAN24A',16,16,'2024-2028','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (17,'LY21A','Class LY21A',17,17,'2021-2025','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (18,'TT22A','Class TT22A',18,18,'2022-2026','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (19,'TKDH23A','Class TKDH23A',19,19,'2023-2027','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (20,'LOG24A','Class LOG24A',20,20,'2024-2028','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `classes` VALUES (21,'pt987','basic python',1,1,'1 2021 2022','2026-10-28 04:51:18','2026-10-28 07:22:21');
INSERT INTO `classes` VALUES (22,'ECO87','kinhtechinhtri',2,25,'2020-2025','2026-10-28 07:38:53','2026-10-28 07:39:03');
INSERT INTO `students` VALUES (1,31,1,'SV0001',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (2,32,2,'SV0002',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (3,33,3,'SV0003',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (4,34,4,'SV0004',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (5,35,5,'SV0005',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (6,36,6,'SV0006',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (7,37,7,'SV0007',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (8,38,8,'SV0008',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (9,39,9,'SV0009',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (10,40,10,'SV0010',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (11,41,11,'SV0011',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (12,42,12,'SV0012',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (13,43,13,'SV0013',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (14,44,14,'SV0014',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (15,45,15,'SV0015',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (16,46,16,'SV0016',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (17,47,17,'SV0017',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (18,48,18,'SV0018',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (19,49,19,'SV0019',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (20,50,20,'SV0020',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (21,51,1,'SV0021',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (22,52,2,'SV0022',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (23,53,3,'SV0023',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (24,54,4,'SV0024',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (25,55,5,'SV0025',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (26,56,6,'SV0026',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (27,57,7,'SV0027',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (28,58,8,'SV0028',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (29,59,9,'SV0029',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (30,60,10,'SV0030',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (31,61,11,'SV0031',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (32,62,12,'SV0032',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (33,63,13,'SV0033',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (34,64,14,'SV0034',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (35,65,15,'SV0035',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (36,66,16,'SV0036',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (37,67,17,'SV0037',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (38,68,18,'SV0038',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (39,69,19,'SV0039',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (40,70,20,'SV0040',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (41,71,1,'SV0041',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (42,72,2,'SV0042',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (43,73,3,'SV0043',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (44,74,4,'SV0044',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (45,75,5,'SV0045',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (46,76,6,'SV0046',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (47,77,7,'SV0047',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (48,78,8,'SV0048',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (49,79,9,'SV0049',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (50,80,10,'SV0050',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (51,81,11,'SV0051',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (52,82,12,'SV0052',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (53,83,13,'SV0053',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (54,84,14,'SV0054',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (55,85,15,'SV0055',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (56,86,16,'SV0056',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (57,87,17,'SV0057',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (58,88,18,'SV0058',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (59,89,19,'SV0059',NULL,'male',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (60,90,20,'SV0060',NULL,'female',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `students` VALUES (61,91,22,'DEMO-X61',NULL,'male',NULL,'2026-10-28 07:05:23','2026-11-01 06:07:49');
INSERT INTO `students` VALUES (74,104,1,'DEMO-S1',NULL,'other',NULL,'2026-11-17 03:10:05','2026-11-17 03:10:05');
INSERT INTO `students` VALUES (75,105,1,'DEMO-S2',NULL,'other',NULL,'2026-11-17 03:10:05','2026-11-17 03:10:05');
INSERT INTO `students` VALUES (76,106,1,'DEMO-S3',NULL,'other',NULL,'2026-11-17 03:10:06','2026-11-17 03:10:06');
INSERT INTO `students` VALUES (77,107,1,'DEMO-S4',NULL,'other',NULL,'2026-11-17 03:10:06','2026-11-17 03:10:06');
INSERT INTO `students` VALUES (78,108,1,'DEMO-S5',NULL,'other',NULL,'2026-11-17 03:10:06','2026-11-17 03:10:06');
INSERT INTO `students` VALUES (79,109,1,'DEMO-S6',NULL,'other',NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `subjects` VALUES (1,'MH001','Programming Fundamentals',3,1,'Overview of the subject Programming Fundamentals.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (2,'MH002','Data Structures and Algorithms',4,1,'Overview of the subject Data Structures and Algorithms.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (3,'MH003','Database Systems',3,1,'Overview of the subject Database Systems.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (4,'MH004','Computer Networks',3,1,'Overview of the subject Computer Networks.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (5,'MH005','Web Programming',3,1,'Overview of the subject Web Programming.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (6,'MH006','Microeconomics',3,2,'Overview of the subject Microeconomics.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (7,'MH007','Macroeconomics',3,2,'Overview of the subject Macroeconomics.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (8,'MH008','English Communication',2,3,'Overview of the subject English Communication.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (9,'MH009','English for Specific Purposes',3,3,'Overview of the subject English for Specific Purposes.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (10,'MH010','Electric Circuits',3,4,'Overview of the subject Electric Circuits.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (11,'MH011','Digital Electronics',3,4,'Overview of the subject Digital Electronics.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (12,'MH012','Engineering Mechanics',3,5,'Overview of the subject Engineering Mechanics.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (13,'MH013','Technical Drawing',2,5,'Overview of the subject Technical Drawing.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (14,'MH014','Strength of Materials',3,6,'Overview of the subject Strength of Materials.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (15,'MH015','Structural Analysis',4,6,'Overview of the subject Structural Analysis.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (16,'MH016','Human Anatomy',4,7,'Overview of the subject Human Anatomy.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (17,'MH017','Pharmacology',3,7,'Overview of the subject Pharmacology.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (18,'MH018','Civil Law',3,8,'Overview of the subject Civil Law.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (19,'MH019','Criminal Law',3,8,'Overview of the subject Criminal Law.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (20,'MH020','Educational Psychology',2,9,'Overview of the subject Educational Psychology.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (21,'MH021','Introduction to Tourism',2,10,'Overview of the subject Introduction to Tourism.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (22,'MH022','Principles of Management',3,11,'Overview of the subject Principles of Management.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (23,'MH023','Principles of Accounting',3,12,'Overview of the subject Principles of Accounting.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (24,'MH024','Financial Accounting',4,12,'Overview of the subject Financial Accounting.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (25,'MH025','Principles of Marketing',3,13,'Overview of the subject Principles of Marketing.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (26,'MH026','Wastewater Treatment Engineering',3,14,'Overview of the subject Wastewater Treatment Engineering.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (27,'MH027','General Chemistry',3,15,'Overview of the subject General Chemistry.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (28,'MH028','Calculus',4,16,'Overview of the subject Calculus.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (29,'MH029','General Physics',3,17,'Overview of the subject General Physics.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (30,'MH030','Basic Graphic Design',3,19,'Overview of the subject Basic Graphic Design.','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `subjects` VALUES (31,'pt987','IT',10,1,'Course for the demo semester.','2026-10-28 05:02:15','2026-10-28 05:03:12');
INSERT INTO `subjects` VALUES (32,'ECO89','ECONOMIC pilit',10,2,'Course for the demo semester.','2026-10-28 07:41:15','2026-10-28 07:41:15');
INSERT INTO `subjects` VALUES (39,'DEMO-M1','Web application practice',1,1,'Sample course for recruiter walkthroughs.','2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `subjects` VALUES (40,'DEMO-M2','Software testing workshop',1,1,'Sample course for recruiter walkthroughs.','2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `subjects` VALUES (41,'DEMO-M3','Portfolio project lab',1,1,'Sample course for recruiter walkthroughs.','2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `semesters` VALUES (1,'Semester 1 2017-2018','2017-2018',1,'2017-09-05','2018-01-15',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (2,'Semester 2 2017-2018','2017-2018',2,'2018-02-10','2018-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (3,'Semester 1 2018-2019','2018-2019',1,'2018-09-05','2019-01-15',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (4,'Semester 2 2018-2019','2018-2019',2,'2019-02-10','2019-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (5,'Semester 1 2019-2020','2019-2020',1,'2019-09-05','2020-01-15',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (6,'Semester 2 2019-2020','2019-2020',2,'2020-02-10','2020-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (7,'Semester 1 2020-2021','2020-2021',1,'2020-09-05','2021-01-15',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (8,'Semester 2 2020-2021','2020-2021',2,'2021-02-10','2021-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (9,'Semester 1 2021-2022','2021-2022',1,'2021-09-05','2022-01-15',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (10,'Semester 2 2021-2022','2021-2022',2,'2022-02-10','2022-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (11,'Semester 1 2022-2023','2022-2023',1,'2022-09-05','2023-01-15',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (12,'Semester 2 2022-2023','2022-2023',2,'2023-02-10','2023-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (13,'Semester 1 2023-2024','2023-2024',1,'2023-09-05','2024-01-15',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (14,'Semester 2 2023-2024','2023-2024',2,'2024-02-10','2024-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (15,'Semester 1 2024-2025','2024-2025',1,'2024-09-05','2025-01-15',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (16,'Semester 2 2024-2025','2024-2025',2,'2025-02-10','2025-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (17,'Semester 1 2025-2026','2025-2026',1,'2025-09-05','2026-01-15',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (18,'Semester 2 2025-2026','2025-2026',2,'2026-02-10','2026-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (19,'Semester 1 2026-2027','2026-2027',3,'2026-09-05','2027-01-15',1,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `semesters` VALUES (20,'Semester 2 2026-2027','2026-2027',2,'2027-02-10','2027-06-20',0,'2026-10-01 01:00:00','2026-11-04 07:59:18');
INSERT INTO `courses` VALUES (1,'LHP001',1,12,19,'D301',4,8,10,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (2,'LHP002',2,9,19,'B105',7,3,5,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (3,'LHP003',3,25,19,'Lab1',3,5,6,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (4,'LHP004',4,22,19,'D301',3,4,7,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (5,'LHP005',5,17,19,'Lab1',3,8,9,40,'2026-10-01 01:00:00','2026-12-18 05:34:19');
INSERT INTO `courses` VALUES (6,'LHP006',6,9,19,'C102',6,7,9,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (7,'LHP007',7,5,19,'Lab2',2,7,10,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (8,'LHP008',8,18,19,'A102',2,6,7,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (9,'LHP009',9,23,19,'B201',3,5,6,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (10,'LHP010',10,16,19,'A101',5,4,6,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (11,'LHP011',11,19,18,'Lab2',3,4,6,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (12,'LHP012',12,16,15,'D301',6,3,4,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (13,'LHP013',13,2,16,'D301',6,6,9,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (14,'LHP014',14,23,15,'C102',2,7,9,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (15,'LHP015',15,13,16,'B105',6,3,5,40,'2026-10-01 01:00:00','2026-12-18 05:34:19');
INSERT INTO `courses` VALUES (16,'LHP016',16,8,17,'Lab3',6,4,5,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (17,'LHP017',17,14,16,'C102',2,2,5,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (18,'LHP018',18,2,18,'Lab2',3,1,2,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (19,'LHP019',19,24,18,'Lab2',4,1,2,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (20,'LHP020',20,13,14,'A203',4,3,4,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (21,'LHP021',21,17,17,'D301',3,1,3,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (22,'LHP022',22,8,14,'Lab3',6,4,6,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (23,'LHP023',23,3,14,'C205',4,2,3,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (24,'LHP024',24,5,14,'A203',6,7,8,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (25,'LHP025',25,13,18,'B304',6,6,7,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (26,'LHP026',26,2,13,'D301',2,8,9,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (27,'LHP027',27,8,18,'C205',3,6,7,40,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (28,'LHP028',28,12,13,'B105',3,6,7,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (29,'LHP029',29,22,13,'B105',7,5,8,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (30,'LHP030',30,1,14,'A102',3,6,8,50,'2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `courses` VALUES (31,'DEMO422',12,1,19,'DEMO422',2,1,2,40,'2026-11-05 01:21:55','2026-11-05 01:21:55');
INSERT INTO `courses` VALUES (38,'DEMO-19-1',39,1,19,'DEMO-LAB-1',2,4,5,20,'2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `courses` VALUES (39,'DEMO-19-2',40,1,19,'DEMO-LAB-2',3,1,2,20,'2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `courses` VALUES (40,'DEMO-19-3',41,1,19,'DEMO-LAB-3',3,10,11,20,'2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `enrollments` VALUES (1,32,15,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,12,'KETOAN24A');
INSERT INTO `enrollments` VALUES (2,41,6,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (3,38,21,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,18,'TT22A');
INSERT INTO `enrollments` VALUES (4,51,28,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (5,13,13,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',2,13,'MKT21A');
INSERT INTO `enrollments` VALUES (6,14,21,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,14,'MT22A');
INSERT INTO `enrollments` VALUES (7,1,11,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (8,51,3,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (9,4,6,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,4,'DDT24A');
INSERT INTO `enrollments` VALUES (10,22,1,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,2,'KT22A');
INSERT INTO `enrollments` VALUES (11,41,12,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (12,40,2,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,20,'LOG24A');
INSERT INTO `enrollments` VALUES (13,12,16,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,12,'KETOAN24A');
INSERT INTO `enrollments` VALUES (14,5,26,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,5,'CK21A');
INSERT INTO `enrollments` VALUES (15,38,10,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,18,'TT22A');
INSERT INTO `enrollments` VALUES (16,1,21,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (17,34,4,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,14,'MT22A');
INSERT INTO `enrollments` VALUES (18,10,24,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,10,'DL22A');
INSERT INTO `enrollments` VALUES (19,20,20,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',2,20,'LOG24A');
INSERT INTO `enrollments` VALUES (20,19,10,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,19,'TKDH23A');
INSERT INTO `enrollments` VALUES (21,23,17,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,3,'NN23A');
INSERT INTO `enrollments` VALUES (22,34,10,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,14,'MT22A');
INSERT INTO `enrollments` VALUES (23,20,27,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,20,'LOG24A');
INSERT INTO `enrollments` VALUES (24,22,5,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,2,'KT22A');
INSERT INTO `enrollments` VALUES (25,53,22,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,13,'MKT21A');
INSERT INTO `enrollments` VALUES (26,23,26,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,3,'NN23A');
INSERT INTO `enrollments` VALUES (27,41,27,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (28,43,19,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,3,'NN23A');
INSERT INTO `enrollments` VALUES (29,3,2,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,3,'NN23A');
INSERT INTO `enrollments` VALUES (30,8,27,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,8,'LUAT24A');
INSERT INTO `enrollments` VALUES (31,17,28,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,17,'LY21A');
INSERT INTO `enrollments` VALUES (32,9,27,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,9,'SP21A');
INSERT INTO `enrollments` VALUES (33,25,4,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,5,'CK21A');
INSERT INTO `enrollments` VALUES (34,56,18,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (35,31,21,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (36,29,25,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,9,'SP21A');
INSERT INTO `enrollments` VALUES (37,35,1,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,15,'HOA23A');
INSERT INTO `enrollments` VALUES (38,39,26,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,19,'TKDH23A');
INSERT INTO `enrollments` VALUES (39,2,17,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,2,'KT22A');
INSERT INTO `enrollments` VALUES (40,45,4,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,5,'CK21A');
INSERT INTO `enrollments` VALUES (41,4,21,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,4,'DDT24A');
INSERT INTO `enrollments` VALUES (42,23,20,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',2,3,'NN23A');
INSERT INTO `enrollments` VALUES (43,43,3,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,3,'NN23A');
INSERT INTO `enrollments` VALUES (44,19,6,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,19,'TKDH23A');
INSERT INTO `enrollments` VALUES (45,33,6,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,13,'MKT21A');
INSERT INTO `enrollments` VALUES (46,16,4,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (47,47,14,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,7,'YD23A');
INSERT INTO `enrollments` VALUES (48,9,10,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,9,'SP21A');
INSERT INTO `enrollments` VALUES (49,2,21,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,2,'KT22A');
INSERT INTO `enrollments` VALUES (50,8,24,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,8,'LUAT24A');
INSERT INTO `enrollments` VALUES (51,31,3,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (52,5,5,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,5,'CK21A');
INSERT INTO `enrollments` VALUES (53,42,18,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,2,'KT22A');
INSERT INTO `enrollments` VALUES (54,10,27,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,10,'DL22A');
INSERT INTO `enrollments` VALUES (55,8,19,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,8,'LUAT24A');
INSERT INTO `enrollments` VALUES (56,51,8,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (57,25,25,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,5,'CK21A');
INSERT INTO `enrollments` VALUES (58,21,6,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (59,10,2,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,10,'DL22A');
INSERT INTO `enrollments` VALUES (60,37,16,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,17,'LY21A');
INSERT INTO `enrollments` VALUES (61,16,21,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (62,49,25,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,9,'SP21A');
INSERT INTO `enrollments` VALUES (63,8,6,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,8,'LUAT24A');
INSERT INTO `enrollments` VALUES (64,38,1,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,18,'TT22A');
INSERT INTO `enrollments` VALUES (65,45,30,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,5,'CK21A');
INSERT INTO `enrollments` VALUES (66,7,11,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,7,'YD23A');
INSERT INTO `enrollments` VALUES (67,51,12,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (68,14,5,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,14,'MT22A');
INSERT INTO `enrollments` VALUES (69,35,9,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,15,'HOA23A');
INSERT INTO `enrollments` VALUES (70,54,20,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',2,14,'MT22A');
INSERT INTO `enrollments` VALUES (71,29,11,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,9,'SP21A');
INSERT INTO `enrollments` VALUES (72,39,2,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,19,'TKDH23A');
INSERT INTO `enrollments` VALUES (73,19,4,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,19,'TKDH23A');
INSERT INTO `enrollments` VALUES (74,20,2,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,20,'LOG24A');
INSERT INTO `enrollments` VALUES (75,8,25,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,8,'LUAT24A');
INSERT INTO `enrollments` VALUES (76,36,3,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (77,19,20,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',2,19,'TKDH23A');
INSERT INTO `enrollments` VALUES (78,28,16,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,8,'LUAT24A');
INSERT INTO `enrollments` VALUES (79,44,16,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,4,'DDT24A');
INSERT INTO `enrollments` VALUES (80,16,5,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (81,54,30,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,14,'MT22A');
INSERT INTO `enrollments` VALUES (82,35,12,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,15,'HOA23A');
INSERT INTO `enrollments` VALUES (83,58,1,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,18,'TT22A');
INSERT INTO `enrollments` VALUES (84,54,14,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,14,'MT22A');
INSERT INTO `enrollments` VALUES (85,40,8,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,20,'LOG24A');
INSERT INTO `enrollments` VALUES (86,44,29,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,4,'DDT24A');
INSERT INTO `enrollments` VALUES (87,5,13,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',2,5,'CK21A');
INSERT INTO `enrollments` VALUES (88,43,6,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,3,'NN23A');
INSERT INTO `enrollments` VALUES (89,29,8,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,9,'SP21A');
INSERT INTO `enrollments` VALUES (90,14,14,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,14,'MT22A');
INSERT INTO `enrollments` VALUES (91,15,27,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,15,'HOA23A');
INSERT INTO `enrollments` VALUES (92,46,29,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,6,'XD22A');
INSERT INTO `enrollments` VALUES (93,51,16,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (94,14,26,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,14,'MT22A');
INSERT INTO `enrollments` VALUES (95,31,24,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (96,49,18,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,9,'SP21A');
INSERT INTO `enrollments` VALUES (97,13,15,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,13,'MKT21A');
INSERT INTO `enrollments` VALUES (98,4,10,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,4,'DDT24A');
INSERT INTO `enrollments` VALUES (99,33,23,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,13,'MKT21A');
INSERT INTO `enrollments` VALUES (100,37,24,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,17,'LY21A');
INSERT INTO `enrollments` VALUES (101,32,16,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,12,'KETOAN24A');
INSERT INTO `enrollments` VALUES (102,12,17,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,12,'KETOAN24A');
INSERT INTO `enrollments` VALUES (103,19,25,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,19,'TKDH23A');
INSERT INTO `enrollments` VALUES (104,24,14,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,4,'DDT24A');
INSERT INTO `enrollments` VALUES (105,32,30,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,12,'KETOAN24A');
INSERT INTO `enrollments` VALUES (106,59,14,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,19,'TKDH23A');
INSERT INTO `enrollments` VALUES (107,20,25,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,20,'LOG24A');
INSERT INTO `enrollments` VALUES (108,26,15,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,6,'XD22A');
INSERT INTO `enrollments` VALUES (109,35,8,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,15,'HOA23A');
INSERT INTO `enrollments` VALUES (110,49,12,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,9,'SP21A');
INSERT INTO `enrollments` VALUES (111,36,29,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (112,16,24,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (113,36,1,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (114,47,26,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,7,'YD23A');
INSERT INTO `enrollments` VALUES (115,54,6,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,14,'MT22A');
INSERT INTO `enrollments` VALUES (116,40,9,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,20,'LOG24A');
INSERT INTO `enrollments` VALUES (117,27,6,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,7,'YD23A');
INSERT INTO `enrollments` VALUES (118,23,27,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,3,'NN23A');
INSERT INTO `enrollments` VALUES (119,2,29,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,2,'KT22A');
INSERT INTO `enrollments` VALUES (120,60,17,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,20,'LOG24A');
INSERT INTO `enrollments` VALUES (121,13,2,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,13,'MKT21A');
INSERT INTO `enrollments` VALUES (122,25,18,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,5,'CK21A');
INSERT INTO `enrollments` VALUES (123,32,8,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,12,'KETOAN24A');
INSERT INTO `enrollments` VALUES (124,31,29,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (125,18,11,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,18,'TT22A');
INSERT INTO `enrollments` VALUES (126,17,5,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,17,'LY21A');
INSERT INTO `enrollments` VALUES (127,31,25,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,11,'QTKD23A');
INSERT INTO `enrollments` VALUES (128,16,19,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (129,24,30,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,4,'DDT24A');
INSERT INTO `enrollments` VALUES (130,41,5,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (131,44,12,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,4,'DDT24A');
INSERT INTO `enrollments` VALUES (132,48,15,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,8,'LUAT24A');
INSERT INTO `enrollments` VALUES (133,47,27,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,7,'YD23A');
INSERT INTO `enrollments` VALUES (134,24,17,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,4,'DDT24A');
INSERT INTO `enrollments` VALUES (135,44,30,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,4,'DDT24A');
INSERT INTO `enrollments` VALUES (136,32,13,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',2,12,'KETOAN24A');
INSERT INTO `enrollments` VALUES (137,48,21,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,8,'LUAT24A');
INSERT INTO `enrollments` VALUES (138,47,5,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,7,'YD23A');
INSERT INTO `enrollments` VALUES (139,42,23,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,2,'KT22A');
INSERT INTO `enrollments` VALUES (140,57,21,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',2,17,'LY21A');
INSERT INTO `enrollments` VALUES (141,52,15,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',4,12,'KETOAN24A');
INSERT INTO `enrollments` VALUES (142,18,4,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,18,'TT22A');
INSERT INTO `enrollments` VALUES (143,6,12,'2024-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,6,'XD22A');
INSERT INTO `enrollments` VALUES (144,59,17,'2025-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,19,'TKDH23A');
INSERT INTO `enrollments` VALUES (145,41,4,'2026-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',3,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (146,16,28,'2023-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,16,'TOAN24A');
INSERT INTO `enrollments` VALUES (147,12,11,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,12,'KETOAN24A');
INSERT INTO `enrollments` VALUES (148,13,16,'2025-09-05','2026-10-01 01:00:00','2026-12-18 12:35:59',4,13,'MKT21A');
INSERT INTO `enrollments` VALUES (149,45,20,'2024-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',2,5,'CK21A');
INSERT INTO `enrollments` VALUES (150,48,27,'2026-02-10','2026-10-01 01:00:00','2026-12-18 12:35:59',3,8,'LUAT24A');
INSERT INTO `enrollments` VALUES (152,1,30,'2024-02-10','2026-10-28 05:30:10','2026-12-18 12:35:59',3,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (154,61,3,'2026-10-28','2026-10-28 07:16:52','2026-12-18 12:35:59',3,22,'ECO87');
INSERT INTO `enrollments` VALUES (155,61,1,'2026-10-28','2026-10-28 07:17:22','2026-12-18 12:35:59',3,22,'ECO87');
INSERT INTO `enrollments` VALUES (156,61,2,'2026-10-28','2026-10-28 07:17:27','2026-12-18 12:35:59',4,22,'ECO87');
INSERT INTO `enrollments` VALUES (157,61,6,'2026-10-28','2026-10-28 07:51:08','2026-12-18 12:35:59',3,22,'ECO87');
INSERT INTO `enrollments` VALUES (165,61,31,'2026-11-17','2026-11-17 02:38:27','2026-12-18 12:35:59',3,22,'ECO87');
INSERT INTO `enrollments` VALUES (206,74,38,'2026-10-19','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (207,75,38,'2026-10-19','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (208,76,38,'2026-10-19','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (209,77,38,'2026-10-19','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (210,78,38,'2026-10-19','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (211,79,38,'2026-10-19','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (212,74,39,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (213,75,39,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (214,76,39,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (215,77,39,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (216,78,39,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (217,79,39,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (218,74,40,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (219,75,40,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (220,76,40,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (221,77,40,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (222,78,40,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `enrollments` VALUES (223,79,40,'2026-11-17','2026-11-17 03:10:07','2026-12-18 12:35:59',1,1,'CNTT21A');
INSERT INTO `grades` VALUES (1,1,7.4,7.1,7.22,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (2,2,6.1,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (3,3,9.5,3.2,5.72,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (4,4,5.2,5.7,5.5,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (5,5,5.9,9.1,7.82,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (6,6,8.0,8.4,8.24,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (7,7,8.3,4.2,5.84,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (8,8,0.0,8.5,5.1,'D','2026-10-01 01:00:00','2026-11-04 09:11:31',0);
INSERT INTO `grades` VALUES (9,9,3.1,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (10,10,5.5,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (11,11,7.2,4.4,5.52,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (12,12,5.6,9.0,7.64,'B','2026-10-01 01:00:00','2026-11-04 10:11:09',0);
INSERT INTO `grades` VALUES (13,13,7.6,7.5,7.54,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (14,14,6.3,4.2,5.04,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (15,15,3.1,2.0,2.44,'F','2026-10-01 01:00:00','2026-11-04 10:50:40',0);
INSERT INTO `grades` VALUES (16,16,7.5,8.2,7.92,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (17,17,7.6,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (18,18,6.6,6.8,6.72,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (19,19,7.7,6.5,6.98,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (20,20,9.8,6.0,7.52,'B','2026-10-01 01:00:00','2026-11-04 10:50:40',0);
INSERT INTO `grades` VALUES (21,21,7.1,5.6,6.2,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (22,22,4.1,1.0,2.24,'F','2026-10-01 01:00:00','2026-11-04 10:50:40',0);
INSERT INTO `grades` VALUES (23,23,8.3,4.8,6.2,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (24,24,8.4,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (25,25,6.4,6.9,6.7,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (26,26,4.9,5.8,5.44,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (27,27,5.9,4.2,4.88,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (28,28,4.9,9.4,7.6,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (29,29,8.7,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (30,30,10.0,8.5,9.1,'A','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (31,31,4.6,9.9,7.78,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (32,32,5.0,7.0,6.2,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (33,33,8.8,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (34,34,9.1,7.2,7.96,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (35,35,9.9,3.4,6.0,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (36,36,4.8,9.4,7.56,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (37,37,3.4,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (38,38,6.1,3.7,4.66,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (39,39,4.0,8.9,6.94,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (40,40,8.0,8.0,8.0,'B','2026-10-01 01:00:00','2026-11-04 10:29:48',0);
INSERT INTO `grades` VALUES (41,41,7.9,3.5,5.26,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (42,42,6.2,4.0,4.88,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (43,43,8.0,9.0,8.6,'A','2026-10-01 01:00:00','2026-11-04 08:53:30',0);
INSERT INTO `grades` VALUES (44,44,9.2,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (45,45,5.0,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (46,46,5.0,8.0,6.8,'C','2026-10-01 01:00:00','2026-11-04 10:29:48',0);
INSERT INTO `grades` VALUES (47,47,7.8,4.9,6.06,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (48,48,9.4,2.0,4.96,'D','2026-10-01 01:00:00','2026-11-04 10:50:40',0);
INSERT INTO `grades` VALUES (49,49,3.2,3.5,3.38,'F','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (50,50,5.4,8.3,7.14,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (51,51,6.8,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (52,52,4.6,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (53,53,6.5,4.1,5.06,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (54,54,8.8,8.2,8.44,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (55,55,4.2,9.8,7.56,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (56,56,8.5,1.0,4.0,'D','2026-10-01 01:00:00','2026-11-04 10:45:29',0);
INSERT INTO `grades` VALUES (57,57,9.8,3.4,5.96,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (58,58,6.1,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (59,59,9.7,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (60,60,6.5,9.3,8.18,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (61,61,6.6,7.0,6.84,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (62,62,3.5,10.0,7.4,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (63,63,5.9,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (64,64,3.5,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (65,65,9.6,7.6,8.4,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (66,66,3.3,3.4,3.36,'F','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (67,67,6.4,7.3,6.94,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (68,68,3.3,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (69,69,6.0,7.0,6.6,'C','2026-10-01 01:00:00','2026-11-04 10:48:03',0);
INSERT INTO `grades` VALUES (70,70,7.9,7.1,7.42,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (71,71,6.7,9.0,8.08,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (72,72,3.3,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (73,73,7.0,7.0,7.0,'B','2026-10-01 01:00:00','2026-11-04 10:29:48',0);
INSERT INTO `grades` VALUES (74,74,3.1,7.8,5.92,'C','2026-10-01 01:00:00','2026-11-04 10:11:09',0);
INSERT INTO `grades` VALUES (75,75,4.5,8.9,7.14,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (76,76,9.9,7.0,8.16,'B','2026-10-01 01:00:00','2026-11-04 08:53:30',0);
INSERT INTO `grades` VALUES (77,77,5.6,9.2,7.76,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (78,78,9.7,3.6,6.04,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (79,79,7.9,5.1,6.22,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (80,80,9.5,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (81,81,6.3,9.6,8.28,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (82,82,5.5,9.0,7.6,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (83,83,4.1,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (84,84,8.1,5.3,6.42,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (85,85,5.7,2.0,3.48,'F','2026-10-01 01:00:00','2026-11-04 10:45:29',0);
INSERT INTO `grades` VALUES (86,86,5.6,4.0,4.64,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (87,87,10.0,7.1,8.26,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (88,88,6.3,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (89,89,7.2,7.0,7.08,'B','2026-10-01 01:00:00','2026-11-04 10:45:29',0);
INSERT INTO `grades` VALUES (90,90,8.0,6.7,7.22,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (91,91,9.2,5.6,7.04,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (92,92,5.7,6.4,6.12,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (93,93,4.7,3.4,3.92,'F','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (94,94,9.3,5.9,7.26,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (95,95,3.9,7.7,6.18,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (96,96,5.0,4.5,4.7,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (97,97,9.0,7.8,8.28,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (98,98,5.5,5.0,5.2,'D','2026-10-01 01:00:00','2026-11-04 10:50:40',0);
INSERT INTO `grades` VALUES (99,99,3.3,9.2,6.84,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (100,100,8.9,8.1,8.42,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (101,101,3.7,6.3,5.26,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (102,102,9.2,4.7,6.5,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (103,103,4.9,8.9,7.3,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (104,104,3.3,5.2,4.44,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (105,105,9.5,8.0,8.6,'A','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (106,106,5.0,7.7,6.62,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (107,107,8.4,4.7,6.18,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (108,108,8.0,9.8,9.08,'A','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (109,109,7.4,8.0,7.76,'B','2026-10-01 01:00:00','2026-11-04 10:45:29',0);
INSERT INTO `grades` VALUES (110,110,7.9,4.4,5.8,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (111,111,7.3,9.1,8.38,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (112,112,6.7,5.9,6.22,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (113,113,9.7,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (114,114,5.6,8.7,7.46,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (115,115,9.1,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (116,116,7.4,7.0,7.16,'B','2026-10-01 01:00:00','2026-11-04 10:48:03',0);
INSERT INTO `grades` VALUES (117,117,8.5,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (118,118,9.5,8.7,9.02,'A','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (119,119,3.0,3.2,3.12,'F','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (120,120,7.9,4.3,5.74,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (121,121,10.0,7.0,8.2,'B','2026-10-01 01:00:00','2026-11-04 10:11:09',0);
INSERT INTO `grades` VALUES (122,122,9.9,7.6,8.52,'A','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (123,123,3.6,4.0,3.84,'F','2026-10-01 01:00:00','2026-11-04 10:45:29',0);
INSERT INTO `grades` VALUES (124,124,9.1,5.2,6.76,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (125,125,8.0,7.1,7.46,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (126,126,6.4,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (127,127,9.0,7.8,8.28,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (128,128,7.1,9.6,8.6,'A','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (129,129,7.5,5.5,6.3,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (130,130,7.6,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (131,131,6.1,10.0,8.44,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (132,132,7.7,3.6,5.24,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (133,133,6.8,7.0,6.92,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (134,134,7.2,3.2,4.8,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (135,135,4.3,7.5,6.22,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (136,136,10.0,8.8,9.28,'A','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (137,137,6.0,6.8,6.48,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (138,138,5.8,NULL,NULL,NULL,'2026-10-01 01:00:00','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (139,139,7.0,6.4,6.64,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (140,140,9.5,3.4,5.84,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (141,141,6.2,5.6,5.84,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (142,142,3.0,6.0,4.8,'D','2026-10-01 01:00:00','2026-11-04 10:29:48',0);
INSERT INTO `grades` VALUES (143,143,7.3,9.9,8.86,'A','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (144,144,5.0,4.3,4.58,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (145,145,5.4,7.0,6.36,'C','2026-10-01 01:00:00','2026-11-04 10:29:48',0);
INSERT INTO `grades` VALUES (146,146,5.1,7.2,6.36,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (147,147,8.2,6.5,7.18,'B','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (148,148,3.7,4.6,4.24,'D','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (149,149,7.1,6.2,6.56,'C','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (150,150,4.1,3.4,3.68,'F','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `grades` VALUES (152,152,NULL,NULL,NULL,NULL,'2026-10-28 05:30:10','2026-10-28 05:30:10',0);
INSERT INTO `grades` VALUES (154,154,7.0,10.0,8.8,'A','2026-10-28 07:16:52','2026-11-04 08:53:30',0);
INSERT INTO `grades` VALUES (155,155,6.0,8.0,7.2,'B','2026-10-28 07:17:22','2026-11-04 10:33:45',0);
INSERT INTO `grades` VALUES (156,156,8.0,6.0,6.8,'C','2026-10-28 07:17:27','2026-11-04 10:11:09',0);
INSERT INTO `grades` VALUES (157,157,6.0,NULL,NULL,NULL,'2026-10-28 07:51:08','2026-12-18 12:31:40',1);
INSERT INTO `grades` VALUES (165,165,NULL,NULL,NULL,NULL,'2026-11-17 02:38:27','2026-11-17 02:38:27',0);
INSERT INTO `grades` VALUES (206,206,9.0,9.0,9.0,'A','2026-11-17 03:10:07','2026-11-17 10:10:07',0);
INSERT INTO `grades` VALUES (207,207,7.0,8.0,7.6,'B','2026-11-17 03:10:07','2026-11-17 10:10:07',0);
INSERT INTO `grades` VALUES (208,208,5.0,6.0,5.6,'C','2026-11-17 03:10:07','2026-11-17 10:10:07',0);
INSERT INTO `grades` VALUES (209,209,3.0,3.0,3.0,'F','2026-11-17 03:10:07','2026-11-17 10:10:07',0);
INSERT INTO `grades` VALUES (210,210,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (211,211,8.0,8.0,8.0,'B','2026-11-17 03:10:07','2026-11-17 10:10:07',0);
INSERT INTO `grades` VALUES (212,212,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (213,213,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (214,214,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (215,215,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (216,216,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (217,217,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (218,218,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (219,219,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (220,220,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (221,221,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (222,222,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `grades` VALUES (223,223,NULL,NULL,NULL,NULL,'2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (1,2,40,'2026-10-10','present',NULL,'2026-10-10 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (2,14,54,'2024-12-09','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (3,6,43,'2026-10-23','present',NULL,'2026-10-23 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (4,10,19,'2026-10-01','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (5,15,52,'2025-05-16','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (6,14,14,'2025-01-06','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (7,16,44,'2025-11-28','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (8,21,38,'2025-11-18','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (9,27,8,'2026-04-28','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (10,8,29,'2026-09-21','late',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (11,16,37,'2026-01-02','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (12,27,15,'2026-05-19','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (13,6,19,'2026-09-18','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (14,25,31,'2026-03-06','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (15,18,42,'2026-02-24','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (16,6,19,'2026-11-13','present',NULL,'2026-11-13 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (17,24,31,'2024-03-01','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (18,30,45,'2024-04-30','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (19,6,4,'2026-09-11','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (20,27,10,'2026-06-02','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (21,20,54,'2024-05-22','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (22,16,44,'2025-10-17','late',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (23,21,4,'2025-10-14','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (24,24,16,'2024-06-14','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (25,18,56,'2026-02-10','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (26,21,48,'2025-09-23','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (27,26,47,'2023-12-25','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (28,18,25,'2026-03-10','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (29,23,42,'2024-06-12','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (30,26,47,'2023-12-18','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (31,25,19,'2026-03-13','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (32,21,38,'2025-12-23','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (33,25,25,'2026-03-20','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (34,4,19,'2026-10-06','excused','Leave request submitted','2026-10-06 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (35,23,33,'2024-05-08','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (36,27,9,'2026-05-12','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (37,21,16,'2025-10-07','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (38,13,32,'2025-04-18','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (39,23,33,'2024-04-24','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (40,24,8,'2024-06-07','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (41,24,10,'2024-05-24','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (42,4,19,'2026-11-03','present',NULL,'2026-11-03 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (43,10,4,'2026-09-17','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (44,21,16,'2025-09-09','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (45,23,33,'2024-03-27','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (46,12,49,'2025-01-03','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (47,11,29,'2026-05-19','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (48,21,38,'2026-01-06','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (49,5,17,'2026-10-20','present',NULL,'2026-10-20 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (50,19,16,'2026-03-11','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (51,4,34,'2026-09-22','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (52,30,45,'2024-05-21','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (53,6,54,'2026-11-06','present',NULL,'2026-11-06 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (54,4,16,'2026-10-20','excused','Leave request submitted','2026-10-20 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (55,27,20,'2026-05-26','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (56,17,59,'2025-03-24','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (57,26,14,'2023-09-25','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (58,26,23,'2023-09-11','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (59,30,45,'2024-05-14','late',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (60,8,32,'2026-09-28','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (61,6,43,'2026-10-02','absent',NULL,'2026-10-02 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (62,5,16,'2026-10-06','present',NULL,'2026-10-06 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (63,27,9,'2026-06-16','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (64,16,37,'2025-10-03','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (65,15,52,'2025-02-28','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (66,21,57,'2025-10-28','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (67,12,35,'2024-11-01','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (68,16,28,'2025-10-03','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (69,8,29,'2026-09-07','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (70,24,37,'2024-05-17','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (71,21,31,'2025-12-02','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (72,30,45,'2024-02-27','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (73,17,12,'2025-02-10','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (74,10,38,'2026-09-10','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (75,10,9,'2026-10-08','present',NULL,'2026-10-08 01:00:00','2026-10-08 01:00:00',0);
INSERT INTO `attendances` VALUES (76,24,10,'2024-05-10','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (77,25,19,'2026-05-29','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (78,5,5,'2026-09-15','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (79,16,12,'2025-10-10','excused','Leave request submitted','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (80,1,58,'2026-09-16','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (81,11,18,'2026-04-28','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (82,25,25,'2026-06-12','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (83,20,23,'2024-06-05','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (84,5,47,'2026-09-22','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (85,4,25,'2026-09-15','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (86,23,42,'2024-05-01','late',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (87,20,20,'2024-04-24','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (88,25,19,'2026-06-05','late',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (89,17,60,'2025-04-21','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (90,2,3,'2026-09-26','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (91,21,1,'2025-12-30','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (92,26,5,'2024-01-15','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (93,15,52,'2025-02-14','absent',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (94,25,29,'2026-06-19','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (95,28,17,'2023-11-28','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (96,19,43,'2026-05-13','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (97,6,33,'2026-09-25','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (98,3,43,'2026-09-15','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (99,29,31,'2023-10-21','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (100,5,47,'2026-10-27','present',NULL,'2026-10-27 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (101,30,45,'2024-04-23','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (102,21,31,'2025-11-25','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (103,10,4,'2026-10-15','present',NULL,'2026-10-15 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (104,25,49,'2026-04-17','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (105,13,13,'2025-06-06','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (106,21,1,'2025-12-09','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (107,25,8,'2026-02-20','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (108,18,49,'2026-03-17','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (109,5,5,'2026-11-03','present',NULL,'2026-11-03 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (110,17,2,'2025-05-19','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (111,28,16,'2023-10-31','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (112,26,5,'2024-01-01','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (113,18,56,'2026-06-09','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (114,4,25,'2026-09-29','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (115,26,39,'2023-09-18','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (116,5,47,'2026-11-17','absent',NULL,'2026-11-17 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (117,26,23,'2023-12-04','absent',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (118,24,10,'2024-05-03','excused','Leave request submitted','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (119,5,41,'2026-09-08','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (120,16,12,'2025-12-19','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (121,18,42,'2026-03-24','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (122,6,4,'2026-10-16','present',NULL,'2026-10-16 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (123,24,16,'2024-04-19','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (124,24,10,'2024-05-31','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (125,15,48,'2025-05-09','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (126,22,53,'2024-02-16','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (127,12,6,'2025-01-10','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (128,5,16,'2026-09-29','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (129,19,43,'2026-04-15','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (130,3,31,'2026-09-22','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (131,26,47,'2024-01-08','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (132,12,49,'2024-11-22','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (133,15,26,'2025-04-18','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (134,5,5,'2026-10-06','late',NULL,'2026-10-06 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (135,25,8,'2026-04-03','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (136,30,32,'2024-03-05','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (137,9,35,'2026-09-29','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (138,20,19,'2024-03-20','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (139,18,42,'2026-03-10','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (140,21,38,'2025-11-11','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (141,3,36,'2026-09-08','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (142,25,29,'2026-02-27','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (143,27,10,'2026-03-17','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (144,6,54,'2026-11-13','excused','Leave request submitted','2026-11-13 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (145,4,41,'2026-09-22','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (146,16,32,'2025-11-07','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (147,30,24,'2024-03-26','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (148,27,9,'2026-04-07','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (149,5,17,'2026-10-13','present',NULL,'2026-10-13 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (150,30,24,'2024-05-28','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (151,25,25,'2026-04-24','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (152,30,45,'2024-02-20','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (153,17,23,'2025-06-02','excused','Leave request submitted','2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (154,2,39,'2026-09-12','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (155,24,10,'2024-02-16','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (156,8,51,'2026-09-14','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (157,8,51,'2026-10-05','late',NULL,'2026-10-05 01:00:00','2026-10-05 01:00:00',0);
INSERT INTO `attendances` VALUES (158,6,19,'2026-10-23','present',NULL,'2026-10-23 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (159,8,29,'2026-09-14','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (160,17,23,'2025-02-24','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (161,20,19,'2024-03-27','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (162,30,44,'2024-03-19','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (163,12,51,'2024-11-08','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (164,12,41,'2024-09-06','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (165,2,40,'2026-09-19','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (166,25,19,'2026-05-22','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (167,28,16,'2023-10-17','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (168,17,59,'2025-03-03','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (169,4,41,'2026-10-13','excused','Leave request submitted','2026-10-13 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (170,16,37,'2025-11-07','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (171,21,48,'2025-12-16','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (172,20,23,'2024-05-01','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (173,20,45,'2024-03-13','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (174,21,16,'2025-11-04','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (175,24,8,'2024-04-05','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (176,26,23,'2023-11-20','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (177,26,39,'2023-10-02','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (178,21,31,'2025-10-21','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (179,20,54,'2024-05-15','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (180,21,2,'2025-09-30','late',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (181,30,32,'2024-04-09','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (182,14,24,'2024-09-09','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (183,17,60,'2025-03-10','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (184,18,42,'2026-02-17','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (185,28,51,'2023-12-19','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (186,6,33,'2026-10-09','late',NULL,'2026-10-09 01:00:00','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (187,4,18,'2026-09-08','present',NULL,'2026-10-01 01:00:00','2026-10-01 01:00:00',0);
INSERT INTO `attendances` VALUES (188,30,54,'2024-02-27','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (189,21,14,'2026-01-13','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (190,28,17,'2023-12-26','absent',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (191,17,60,'2025-04-14','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (192,18,25,'2026-06-16','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (193,22,53,'2024-06-14','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (194,1,58,'2026-09-23','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (195,28,17,'2024-01-09','present',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (196,18,49,'2026-03-03','absent',NULL,'2026-10-01 01:00:00','2026-12-18 06:18:00',0);
INSERT INTO `attendances` VALUES (197,17,59,'2025-05-26','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (198,3,51,'2026-09-29','present',NULL,'2026-10-01 01:00:00','2026-12-18 06:08:32',0);
INSERT INTO `attendances` VALUES (199,14,24,'2024-12-30','late',NULL,'2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (200,16,13,'2025-10-24','excused','Leave request submitted','2026-10-01 01:00:00','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (202,3,31,'2026-11-03','absent',NULL,'2026-11-04 08:13:25','2026-12-18 06:20:46',0);
INSERT INTO `attendances` VALUES (203,3,36,'2026-11-03','absent',NULL,'2026-11-04 08:13:25','2026-12-18 06:20:46',0);
INSERT INTO `attendances` VALUES (204,3,43,'2026-11-03','absent',NULL,'2026-11-04 08:13:25','2026-12-18 06:20:46',0);
INSERT INTO `attendances` VALUES (205,3,51,'2026-11-03','excused',NULL,'2026-11-04 08:13:25','2026-12-18 06:20:46',0);
INSERT INTO `attendances` VALUES (206,3,61,'2026-11-03','excused',NULL,'2026-11-04 08:13:25','2026-12-18 06:20:46',0);
INSERT INTO `attendances` VALUES (208,2,3,'2026-11-14','absent',NULL,'2026-11-14 10:11:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (209,2,10,'2026-11-14','absent',NULL,'2026-11-14 10:11:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (210,2,13,'2026-11-14','absent',NULL,'2026-11-14 10:11:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (211,2,20,'2026-11-14','late',NULL,'2026-11-14 10:11:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (212,2,39,'2026-11-14','absent',NULL,'2026-11-14 10:11:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (213,2,40,'2026-11-14','excused',NULL,'2026-11-14 10:11:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (214,2,61,'2026-11-14','excused',NULL,'2026-11-14 10:11:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (216,2,3,'2026-11-07','absent',NULL,'2026-11-07 10:14:42','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (217,2,10,'2026-11-07','absent',NULL,'2026-11-07 10:14:42','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (218,2,13,'2026-11-07','excused',NULL,'2026-11-07 10:14:42','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (219,2,20,'2026-11-07','absent',NULL,'2026-11-07 10:14:42','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (220,2,39,'2026-11-07','absent',NULL,'2026-11-07 10:14:42','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (221,2,40,'2026-11-07','excused',NULL,'2026-11-07 10:14:42','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (222,2,61,'2026-11-07','excused',NULL,'2026-11-07 10:14:42','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (224,2,3,'2026-10-31','absent',NULL,'2026-11-04 10:15:05','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (225,2,10,'2026-10-31','present',NULL,'2026-11-04 10:15:05','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (226,2,13,'2026-10-31','present',NULL,'2026-11-04 10:15:05','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (227,2,20,'2026-10-31','late',NULL,'2026-11-04 10:15:05','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (228,2,39,'2026-10-31','absent',NULL,'2026-11-04 10:15:05','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (229,2,40,'2026-10-31','excused',NULL,'2026-11-04 10:15:05','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (230,2,61,'2026-10-31','late',NULL,'2026-11-04 10:15:05','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (232,6,4,'2026-12-04','absent',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (233,6,8,'2026-12-04','late',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (234,6,19,'2026-12-04','present',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (235,6,21,'2026-12-04','late',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (236,6,27,'2026-12-04','late',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (237,6,33,'2026-12-04','late',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (238,6,41,'2026-12-04','absent',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (239,6,43,'2026-12-04','absent',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (240,6,54,'2026-12-04','absent',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (241,6,61,'2026-12-04','absent',NULL,'2026-12-04 10:17:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (243,6,4,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (244,6,8,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (245,6,19,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (246,6,21,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (247,6,27,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (248,6,33,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (249,6,41,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (250,6,43,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (251,6,54,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (252,6,61,'2026-11-27','absent',NULL,'2026-11-27 10:20:39','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (254,6,4,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (255,6,8,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (256,6,19,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (257,6,21,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (258,6,27,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (259,6,33,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (260,6,41,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (261,6,43,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (262,6,54,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (263,6,61,'2026-11-20','absent',NULL,'2026-11-20 10:21:56','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (265,6,4,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (266,6,8,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (267,6,19,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (268,6,21,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (269,6,27,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (270,6,33,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (271,6,41,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (272,6,43,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (273,6,54,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (274,6,61,'2026-10-30','absent',NULL,'2026-11-04 10:22:38','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (276,5,5,'2026-12-01','absent',NULL,'2026-12-01 10:25:40','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (277,5,14,'2026-12-01','absent',NULL,'2026-12-01 10:25:40','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (278,5,16,'2026-12-01','absent',NULL,'2026-12-01 10:25:40','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (279,5,17,'2026-12-01','absent',NULL,'2026-12-01 10:25:40','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (280,5,22,'2026-12-01','absent',NULL,'2026-12-01 10:25:40','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (281,5,41,'2026-12-01','absent',NULL,'2026-12-01 10:25:40','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (282,5,47,'2026-12-01','absent',NULL,'2026-12-01 10:25:40','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (284,5,5,'2026-11-24','absent',NULL,'2026-11-24 10:26:09','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (285,5,14,'2026-11-24','absent',NULL,'2026-11-24 10:26:09','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (286,5,16,'2026-11-24','absent',NULL,'2026-11-24 10:26:09','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (287,5,17,'2026-11-24','absent',NULL,'2026-11-24 10:26:09','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (288,5,22,'2026-11-24','absent',NULL,'2026-11-24 10:26:09','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (289,5,41,'2026-11-24','absent',NULL,'2026-11-24 10:26:09','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (290,5,47,'2026-11-24','absent',NULL,'2026-11-24 10:26:09','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (292,5,5,'2026-11-10','absent',NULL,'2026-11-10 10:26:36','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (293,5,14,'2026-11-10','absent',NULL,'2026-11-10 10:26:36','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (294,5,16,'2026-11-10','absent',NULL,'2026-11-10 10:26:36','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (295,5,17,'2026-11-10','absent',NULL,'2026-11-10 10:26:36','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (296,5,22,'2026-11-10','absent',NULL,'2026-11-10 10:26:36','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (297,5,41,'2026-11-10','absent',NULL,'2026-11-10 10:26:36','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (298,5,47,'2026-11-10','absent',NULL,'2026-11-10 10:26:36','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (299,4,16,'2026-11-17','absent',NULL,'2026-11-17 10:30:10','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (300,4,18,'2026-11-17','absent',NULL,'2026-11-17 10:30:10','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (301,4,19,'2026-11-17','absent',NULL,'2026-11-17 10:30:10','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (302,4,25,'2026-11-17','absent',NULL,'2026-11-17 10:30:10','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (303,4,34,'2026-11-17','absent',NULL,'2026-11-17 10:30:10','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (304,4,41,'2026-11-17','absent',NULL,'2026-11-17 10:30:10','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (305,4,45,'2026-11-17','excused',NULL,'2026-11-17 10:30:10','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (306,4,16,'2026-11-10','absent',NULL,'2026-11-10 10:30:31','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (307,4,18,'2026-11-10','late',NULL,'2026-11-10 10:30:31','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (308,4,19,'2026-11-10','absent',NULL,'2026-11-10 10:30:31','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (309,4,25,'2026-11-10','absent',NULL,'2026-11-10 10:30:31','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (310,4,34,'2026-11-10','absent',NULL,'2026-11-10 10:30:31','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (311,4,41,'2026-11-10','absent',NULL,'2026-11-10 10:30:31','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (312,4,45,'2026-11-10','absent',NULL,'2026-11-10 10:30:31','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (313,4,16,'2026-10-27','excused',NULL,'2026-11-04 10:30:50','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (314,4,18,'2026-10-27','absent',NULL,'2026-11-04 10:30:50','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (315,4,19,'2026-10-27','late',NULL,'2026-11-04 10:30:50','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (316,4,25,'2026-10-27','absent',NULL,'2026-11-04 10:30:50','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (317,4,34,'2026-10-27','absent',NULL,'2026-11-04 10:30:50','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (318,4,41,'2026-10-27','late',NULL,'2026-11-04 10:30:50','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (319,4,45,'2026-10-27','excused',NULL,'2026-11-04 10:30:50','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (321,1,22,'2026-11-11','late',NULL,'2026-11-11 10:35:25','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (322,1,35,'2026-11-11','absent',NULL,'2026-11-11 10:35:25','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (323,1,36,'2026-11-11','absent',NULL,'2026-11-11 10:35:25','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (324,1,38,'2026-11-11','absent',NULL,'2026-11-11 10:35:25','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (325,1,58,'2026-11-11','absent',NULL,'2026-11-11 10:35:25','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (326,1,61,'2026-11-11','absent',NULL,'2026-11-11 10:35:25','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (328,1,22,'2026-11-04','absent',NULL,'2026-11-04 10:36:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (329,1,35,'2026-11-04','absent',NULL,'2026-11-04 10:36:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (330,1,36,'2026-11-04','absent',NULL,'2026-11-04 10:36:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (331,1,38,'2026-11-04','absent',NULL,'2026-11-04 10:36:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (332,1,58,'2026-11-04','absent',NULL,'2026-11-04 10:36:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (333,1,61,'2026-11-04','absent',NULL,'2026-11-04 10:36:33','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (335,1,22,'2026-10-28','absent',NULL,'2026-11-04 10:37:01','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (336,1,35,'2026-10-28','absent',NULL,'2026-11-04 10:37:01','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (337,1,36,'2026-10-28','present',NULL,'2026-11-04 10:37:01','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (338,1,38,'2026-10-28','excused',NULL,'2026-11-04 10:37:01','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (339,1,58,'2026-10-28','late',NULL,'2026-11-04 10:37:01','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (340,1,61,'2026-10-28','excused',NULL,'2026-11-04 10:37:01','2026-12-18 06:43:36',0);
INSERT INTO `attendances` VALUES (341,8,29,'2026-11-02','excused',NULL,'2026-11-04 10:45:45','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (342,8,32,'2026-11-02','excused',NULL,'2026-11-04 10:45:45','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (343,8,35,'2026-11-02','excused',NULL,'2026-11-04 10:45:45','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (344,8,40,'2026-11-02','excused',NULL,'2026-11-04 10:45:45','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (345,8,51,'2026-11-02','excused',NULL,'2026-11-04 10:45:45','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (346,9,35,'2026-11-03','excused',NULL,'2026-11-04 10:48:15','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (347,9,40,'2026-11-03','excused',NULL,'2026-11-04 10:48:15','2026-12-18 05:58:44',0);
INSERT INTO `attendances` VALUES (423,38,74,'2026-11-16','late','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (424,38,74,'2026-11-09','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (425,38,74,'2026-11-02','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (426,38,74,'2026-10-26','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (427,38,74,'2026-10-19','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (428,38,75,'2026-11-16','excused','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (429,38,75,'2026-11-09','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (430,38,75,'2026-11-02','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (431,38,75,'2026-10-26','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (432,38,75,'2026-10-19','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (433,38,76,'2026-11-16','absent','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (434,38,76,'2026-11-09','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (435,38,76,'2026-11-02','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (436,38,76,'2026-10-26','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (437,38,76,'2026-10-19','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (438,38,77,'2026-11-16','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (439,38,77,'2026-11-09','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (440,38,77,'2026-11-02','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (441,38,77,'2026-10-26','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (442,38,77,'2026-10-19','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (443,38,78,'2026-11-16','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (444,38,78,'2026-11-09','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (445,38,78,'2026-11-02','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (446,38,78,'2026-10-26','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (447,38,78,'2026-10-19','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (448,38,79,'2026-11-16','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (449,38,79,'2026-11-09','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (450,38,79,'2026-11-02','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (451,38,79,'2026-10-26','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (452,38,79,'2026-10-19','present','Demo attendance record','2026-11-17 03:10:07','2026-11-17 03:10:07',0);
INSERT INTO `attendances` VALUES (453,5,5,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (454,5,5,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (455,5,5,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (456,5,5,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (457,5,5,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (458,5,5,'2026-10-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (459,5,5,'2026-11-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (460,13,5,'2025-06-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (461,13,5,'2025-04-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (462,26,5,'2023-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (463,26,5,'2023-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (464,26,5,'2023-11-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (465,26,5,'2023-12-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (466,26,5,'2023-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (467,26,5,'2023-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (468,26,5,'2023-12-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (469,26,5,'2023-12-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (470,26,5,'2024-01-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (471,4,25,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (472,4,25,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (473,4,25,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (474,4,25,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (475,4,25,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (476,4,25,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (477,18,25,'2026-02-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (478,18,25,'2026-02-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (479,18,25,'2026-03-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (480,18,25,'2026-03-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (481,18,25,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (482,18,25,'2026-02-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (483,18,25,'2026-06-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (484,25,25,'2026-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (485,25,25,'2026-04-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (486,25,25,'2026-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (487,25,25,'2026-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (488,25,25,'2026-05-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (489,25,25,'2026-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (490,25,25,'2026-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (491,25,25,'2026-06-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (492,25,25,'2026-03-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (493,25,25,'2026-04-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (494,4,45,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (495,4,45,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (496,4,45,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (497,4,45,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (498,4,45,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (499,4,45,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (500,4,45,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (501,4,45,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (502,20,45,'2024-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (503,20,45,'2024-03-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (504,20,45,'2024-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (505,20,45,'2024-05-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (506,20,45,'2024-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (507,20,45,'2024-05-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (508,20,45,'2024-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (509,30,45,'2024-03-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (510,30,45,'2024-05-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (511,30,45,'2024-03-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (512,30,45,'2024-04-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (513,30,45,'2024-03-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (514,11,1,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (515,11,1,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (516,21,1,'2025-09-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (517,21,1,'2025-10-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (518,21,1,'2026-01-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (519,21,1,'2025-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (520,21,1,'2025-10-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (521,21,1,'2025-11-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (522,21,1,'2025-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (523,21,1,'2025-11-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (524,21,1,'2025-12-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (525,21,1,'2025-11-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (526,21,1,'2025-11-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (527,21,1,'2025-12-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (528,21,1,'2026-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (529,21,1,'2025-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (530,21,1,'2025-12-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (531,21,1,'2025-10-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (532,30,1,'2024-03-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (533,30,1,'2024-05-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (534,30,1,'2024-03-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (535,30,1,'2024-04-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (536,30,1,'2024-03-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (537,30,1,'2024-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (538,30,1,'2024-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (539,30,1,'2024-04-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (540,30,1,'2024-04-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (541,30,1,'2024-05-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (542,30,1,'2024-05-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (543,6,21,'2026-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (544,6,21,'2026-10-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (545,6,21,'2026-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (546,6,21,'2026-10-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (547,6,21,'2026-11-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (548,6,21,'2026-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (549,6,21,'2026-10-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (550,6,21,'2026-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (551,6,21,'2026-11-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (552,4,41,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (553,4,41,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (554,4,41,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (555,4,41,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (556,4,41,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (557,4,41,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (558,5,41,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (559,5,41,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (560,5,41,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (561,5,41,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (562,5,41,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (563,5,41,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (564,5,41,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (565,5,41,'2026-10-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (566,5,41,'2026-11-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (567,6,41,'2026-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (568,6,41,'2026-10-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (569,6,41,'2026-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (570,6,41,'2026-10-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (571,6,41,'2026-11-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (572,6,41,'2026-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (573,6,41,'2026-10-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (574,6,41,'2026-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (575,6,41,'2026-11-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (576,12,41,'2025-01-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (577,12,41,'2024-11-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (578,12,41,'2024-11-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (579,12,41,'2025-01-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (580,12,41,'2024-11-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (581,27,41,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (582,27,41,'2026-04-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (583,27,41,'2026-05-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (584,27,41,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (585,27,41,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (586,27,41,'2026-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (587,27,41,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (588,27,41,'2026-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (589,6,4,'2026-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (590,6,4,'2026-10-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (591,6,4,'2026-11-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (592,6,4,'2026-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (593,6,4,'2026-10-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (594,6,4,'2026-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (595,6,4,'2026-11-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (596,10,4,'2026-10-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (597,10,4,'2026-10-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (598,10,4,'2026-09-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (599,21,4,'2025-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (600,21,4,'2025-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (601,21,4,'2025-09-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (602,21,4,'2026-01-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (603,21,4,'2025-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (604,21,4,'2025-10-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (605,21,4,'2025-11-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (606,21,4,'2025-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (607,21,4,'2025-11-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (608,21,4,'2025-12-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (609,21,4,'2025-11-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (610,21,4,'2025-11-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (611,21,4,'2025-12-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (612,21,4,'2026-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (613,21,4,'2025-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (614,21,4,'2025-12-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (615,21,4,'2025-10-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (616,14,24,'2025-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (617,14,24,'2024-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (618,17,24,'2025-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (619,17,24,'2025-02-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (620,17,24,'2025-02-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (621,17,24,'2025-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (622,17,24,'2025-03-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (623,17,24,'2025-03-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (624,17,24,'2025-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (625,17,24,'2025-03-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (626,17,24,'2025-04-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (627,17,24,'2025-04-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (628,30,24,'2024-03-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (629,30,24,'2024-04-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (630,30,24,'2024-03-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (631,30,24,'2024-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (632,30,24,'2024-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (633,30,24,'2024-04-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (634,30,24,'2024-04-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (635,30,24,'2024-05-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (636,30,24,'2024-05-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (637,12,44,'2025-01-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (638,12,44,'2024-11-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (639,12,44,'2024-09-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (640,12,44,'2024-11-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (641,12,44,'2025-01-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (642,12,44,'2024-11-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (643,16,44,'2025-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (644,16,44,'2025-12-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (645,16,44,'2025-10-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (646,16,44,'2025-10-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (647,16,44,'2025-11-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (648,16,44,'2026-01-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (649,29,44,'2023-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (650,30,44,'2024-03-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (651,30,44,'2024-05-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (652,30,44,'2024-03-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (653,30,44,'2024-04-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (654,30,44,'2024-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (655,30,44,'2024-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (656,30,44,'2024-04-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (657,30,44,'2024-04-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (658,30,44,'2024-05-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (659,30,44,'2024-05-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (660,2,10,'2026-09-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (661,2,10,'2026-09-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (662,2,10,'2026-09-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (663,2,10,'2026-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (664,24,10,'2024-04-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (665,24,10,'2024-06-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (666,24,10,'2024-04-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (667,24,10,'2024-06-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (668,24,10,'2024-03-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (669,24,10,'2024-05-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (670,27,10,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (671,27,10,'2026-04-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (672,27,10,'2026-05-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (673,27,10,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (674,27,10,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (675,27,10,'2026-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (676,6,61,'2026-11-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (677,6,61,'2026-11-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (678,27,15,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (679,27,15,'2026-04-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (680,27,15,'2026-05-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (681,27,15,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (682,27,15,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (683,27,15,'2026-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (684,27,15,'2026-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (685,1,35,'2026-09-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (686,1,35,'2026-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (687,8,35,'2026-09-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (688,8,35,'2026-09-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (689,8,35,'2026-09-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (690,8,35,'2026-09-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (691,8,35,'2026-10-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (692,12,35,'2025-01-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (693,12,35,'2024-09-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (694,12,35,'2024-11-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (695,12,35,'2025-01-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (696,12,35,'2024-11-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (697,11,12,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (698,11,12,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (699,16,12,'2025-10-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (700,16,12,'2025-10-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (701,16,12,'2025-11-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (702,16,12,'2026-01-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (703,16,12,'2025-10-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (704,16,12,'2025-11-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (705,17,12,'2025-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (706,17,12,'2025-02-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (707,17,12,'2025-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (708,17,12,'2025-03-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (709,17,12,'2025-03-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (710,17,12,'2025-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (711,17,12,'2025-03-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (712,17,12,'2025-04-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (713,17,12,'2025-04-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (714,8,32,'2026-09-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (715,8,32,'2026-09-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (716,8,32,'2026-09-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (717,8,32,'2026-10-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (718,13,32,'2025-06-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (719,15,32,'2025-04-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (720,15,32,'2025-05-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (721,15,32,'2025-02-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (722,15,32,'2025-02-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (723,15,32,'2025-05-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (724,16,32,'2025-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (725,16,32,'2025-12-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (726,16,32,'2025-10-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (727,16,32,'2025-10-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (728,16,32,'2026-01-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (729,16,32,'2025-10-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (730,16,32,'2025-11-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (731,30,32,'2024-03-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (732,30,32,'2024-05-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (733,30,32,'2024-03-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (734,30,32,'2024-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (735,30,32,'2024-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (736,30,32,'2024-04-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (737,30,32,'2024-04-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (738,30,32,'2024-05-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (739,30,32,'2024-05-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (740,15,52,'2025-04-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (741,15,52,'2025-05-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (742,17,2,'2025-02-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (743,17,2,'2025-02-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (744,17,2,'2025-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (745,17,2,'2025-03-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (746,17,2,'2025-03-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (747,17,2,'2025-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (748,17,2,'2025-03-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (749,17,2,'2025-04-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (750,17,2,'2025-04-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (751,21,2,'2025-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (752,21,2,'2025-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (753,21,2,'2025-10-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (754,21,2,'2026-01-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (755,21,2,'2025-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (756,21,2,'2025-10-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (757,21,2,'2025-11-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (758,21,2,'2025-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (759,21,2,'2025-11-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (760,21,2,'2025-12-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (761,21,2,'2025-11-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (762,21,2,'2025-11-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (763,21,2,'2025-12-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (764,21,2,'2026-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (765,21,2,'2025-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (766,21,2,'2025-12-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (767,21,2,'2025-10-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (768,29,2,'2023-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (769,1,22,'2026-09-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (770,1,22,'2026-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (771,5,22,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (772,5,22,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (773,5,22,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (774,5,22,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (775,5,22,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (776,5,22,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (777,5,22,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (778,5,22,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (779,5,22,'2026-10-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (780,5,22,'2026-11-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (781,18,42,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (782,18,42,'2026-03-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (783,18,42,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (784,18,42,'2026-02-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (785,18,42,'2026-06-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (786,23,42,'2024-03-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (787,23,42,'2024-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (788,23,42,'2024-05-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (789,2,20,'2026-09-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (790,2,20,'2026-09-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (791,2,20,'2026-09-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (792,2,20,'2026-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (793,20,20,'2024-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (794,20,20,'2024-03-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (795,20,20,'2024-05-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (796,20,20,'2024-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (797,20,20,'2024-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (798,20,20,'2024-05-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (799,20,20,'2024-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (800,25,20,'2026-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (801,25,20,'2026-04-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (802,25,20,'2026-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (803,25,20,'2026-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (804,25,20,'2026-05-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (805,25,20,'2026-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (806,25,20,'2026-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (807,25,20,'2026-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (808,25,20,'2026-06-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (809,25,20,'2026-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (810,25,20,'2026-06-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (811,25,20,'2026-03-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (812,25,20,'2026-04-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (813,27,20,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (814,27,20,'2026-04-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (815,27,20,'2026-05-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (816,27,20,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (817,27,20,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (818,27,20,'2026-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (819,27,20,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (820,2,40,'2026-09-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (821,2,40,'2026-09-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (822,8,40,'2026-09-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (823,8,40,'2026-09-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (824,8,40,'2026-09-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (825,8,40,'2026-09-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (826,8,40,'2026-10-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (827,9,40,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (828,17,60,'2025-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (829,17,60,'2025-02-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (830,17,60,'2025-02-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (831,17,60,'2025-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (832,17,60,'2025-03-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (833,17,60,'2025-03-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (834,17,60,'2025-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (835,6,8,'2026-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (836,6,8,'2026-10-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (837,6,8,'2026-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (838,6,8,'2026-10-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (839,6,8,'2026-11-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (840,6,8,'2026-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (841,6,8,'2026-10-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (842,6,8,'2026-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (843,6,8,'2026-11-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (844,19,8,'2026-03-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (845,19,8,'2026-04-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (846,19,8,'2026-05-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (847,24,8,'2024-02-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (848,24,8,'2024-05-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (849,24,8,'2024-05-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (850,24,8,'2024-05-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (851,24,8,'2024-05-31','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (852,24,8,'2024-04-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (853,24,8,'2024-06-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (854,24,8,'2024-03-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (855,24,8,'2024-05-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (856,25,8,'2026-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (857,25,8,'2026-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (858,25,8,'2026-05-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (859,25,8,'2026-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (860,25,8,'2026-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (861,25,8,'2026-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (862,25,8,'2026-06-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (863,25,8,'2026-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (864,25,8,'2026-06-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (865,25,8,'2026-03-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (866,25,8,'2026-04-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (867,27,8,'2026-04-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (868,27,8,'2026-05-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (869,27,8,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (870,27,8,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (871,27,8,'2026-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (872,27,8,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (873,27,8,'2026-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (874,16,28,'2025-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (875,16,28,'2025-12-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (876,16,28,'2025-10-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (877,16,28,'2025-11-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (878,16,28,'2026-01-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (879,16,28,'2025-10-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (880,16,28,'2025-11-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (881,15,48,'2025-04-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (882,15,48,'2025-02-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (883,15,48,'2025-02-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (884,15,48,'2025-05-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (885,21,48,'2025-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (886,21,48,'2025-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (887,21,48,'2025-09-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (888,21,48,'2025-10-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (889,21,48,'2026-01-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (890,21,48,'2025-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (891,21,48,'2025-10-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (892,21,48,'2025-11-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (893,21,48,'2025-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (894,21,48,'2025-11-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (895,21,48,'2025-12-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (896,21,48,'2025-11-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (897,21,48,'2025-11-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (898,21,48,'2025-12-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (899,21,48,'2026-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (900,21,48,'2025-10-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (901,27,48,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (902,27,48,'2026-04-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (903,27,48,'2026-05-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (904,27,48,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (905,27,48,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (906,27,48,'2026-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (907,27,48,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (908,27,48,'2026-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (909,5,17,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (910,5,17,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (911,5,17,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (912,5,17,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (913,5,17,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (914,5,17,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (915,5,17,'2026-10-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (916,5,17,'2026-11-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (917,28,17,'2023-10-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (918,28,17,'2023-10-31','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (919,28,17,'2023-12-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (920,16,37,'2025-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (921,16,37,'2025-12-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (922,16,37,'2025-10-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (923,16,37,'2025-10-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (924,16,37,'2025-11-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (925,24,37,'2024-04-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (926,24,37,'2024-06-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (927,24,37,'2024-02-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (928,24,37,'2024-05-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (929,24,37,'2024-05-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (930,24,37,'2024-05-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (931,24,37,'2024-05-31','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (932,24,37,'2024-04-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (933,24,37,'2024-06-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (934,24,37,'2024-03-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (935,21,57,'2025-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (936,21,57,'2025-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (937,21,57,'2025-09-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (938,21,57,'2025-10-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (939,21,57,'2026-01-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (940,21,57,'2025-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (941,21,57,'2025-10-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (942,21,57,'2025-11-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (943,21,57,'2025-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (944,21,57,'2025-11-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (945,21,57,'2025-12-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (946,21,57,'2025-11-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (947,21,57,'2025-11-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (948,21,57,'2025-12-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (949,21,57,'2026-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (950,21,57,'2025-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (951,21,57,'2025-12-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (952,2,13,'2026-09-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (953,2,13,'2026-09-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (954,2,13,'2026-09-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (955,2,13,'2026-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (956,13,13,'2025-04-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (957,15,13,'2025-04-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (958,15,13,'2025-05-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (959,15,13,'2025-02-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (960,15,13,'2025-02-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (961,15,13,'2025-05-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (962,16,13,'2025-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (963,16,13,'2025-12-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (964,16,13,'2025-10-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (965,16,13,'2025-11-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (966,16,13,'2026-01-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (967,16,13,'2025-10-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (968,16,13,'2025-11-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (969,6,33,'2026-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (970,6,33,'2026-10-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (971,6,33,'2026-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (972,6,33,'2026-10-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (973,6,33,'2026-11-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (974,6,33,'2026-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (975,6,33,'2026-11-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (976,23,33,'2024-05-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (977,23,33,'2024-06-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (978,5,14,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (979,5,14,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (980,5,14,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (981,5,14,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (982,5,14,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (983,5,14,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (984,5,14,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (985,5,14,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (986,5,14,'2026-10-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (987,5,14,'2026-11-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (988,14,14,'2024-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (989,14,14,'2024-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (990,14,14,'2024-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (991,21,14,'2025-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (992,21,14,'2025-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (993,21,14,'2025-09-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (994,21,14,'2025-10-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (995,21,14,'2025-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (996,21,14,'2025-10-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (997,21,14,'2025-11-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (998,21,14,'2025-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (999,21,14,'2025-11-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1000,21,14,'2025-12-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1001,21,14,'2025-11-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1002,21,14,'2025-11-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1003,21,14,'2025-12-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1004,21,14,'2026-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1005,21,14,'2025-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1006,21,14,'2025-12-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1007,21,14,'2025-10-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1008,26,14,'2024-01-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1009,26,14,'2024-01-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1010,26,14,'2023-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1011,26,14,'2023-11-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1012,26,14,'2023-12-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1013,26,14,'2023-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1014,26,14,'2023-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1015,26,14,'2023-12-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1016,26,14,'2023-12-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1017,26,14,'2024-01-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1018,4,34,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1019,4,34,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1020,4,34,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1021,4,34,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1022,4,34,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1023,4,34,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1024,4,34,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1025,10,34,'2026-09-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1026,10,34,'2026-10-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1027,10,34,'2026-10-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1028,10,34,'2026-10-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1029,10,34,'2026-09-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1030,6,54,'2026-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1031,6,54,'2026-10-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1032,6,54,'2026-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1033,6,54,'2026-10-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1034,6,54,'2026-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1035,6,54,'2026-10-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1036,6,54,'2026-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1037,14,54,'2025-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1038,14,54,'2024-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1039,14,54,'2024-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1040,20,54,'2024-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1041,20,54,'2024-03-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1042,20,54,'2024-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1043,20,54,'2024-05-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1044,20,54,'2024-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1045,20,54,'2024-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1046,30,54,'2024-03-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1047,30,54,'2024-05-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1048,30,54,'2024-03-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1049,30,54,'2024-04-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1050,30,54,'2024-03-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1051,30,54,'2024-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1052,30,54,'2024-04-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1053,30,54,'2024-04-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1054,30,54,'2024-05-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1055,30,54,'2024-05-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1056,2,3,'2026-09-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1057,2,3,'2026-09-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1058,2,3,'2026-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1059,17,23,'2025-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1060,17,23,'2025-02-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1061,17,23,'2025-03-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1062,17,23,'2025-03-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1063,17,23,'2025-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1064,17,23,'2025-03-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1065,17,23,'2025-04-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1066,17,23,'2025-04-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1067,20,23,'2024-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1068,20,23,'2024-03-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1069,20,23,'2024-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1070,20,23,'2024-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1071,20,23,'2024-05-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1072,20,23,'2024-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1073,26,23,'2024-01-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1074,26,23,'2024-01-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1075,26,23,'2023-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1076,26,23,'2023-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1077,26,23,'2023-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1078,26,23,'2023-12-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1079,26,23,'2023-12-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1080,26,23,'2024-01-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1081,27,23,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1082,27,23,'2026-04-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1083,27,23,'2026-05-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1084,27,23,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1085,27,23,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1086,27,23,'2026-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1087,27,23,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1088,27,23,'2026-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1089,3,43,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1090,3,43,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1091,3,43,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1092,6,43,'2026-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1093,6,43,'2026-10-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1094,6,43,'2026-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1095,6,43,'2026-11-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1096,6,43,'2026-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1097,6,43,'2026-10-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1098,6,43,'2026-11-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1099,19,43,'2026-03-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1100,3,31,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1101,3,31,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1102,3,31,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1103,21,31,'2025-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1104,21,31,'2025-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1105,21,31,'2025-09-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1106,21,31,'2025-10-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1107,21,31,'2026-01-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1108,21,31,'2025-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1109,21,31,'2025-10-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1110,21,31,'2025-11-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1111,21,31,'2025-11-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1112,21,31,'2025-11-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1113,21,31,'2025-12-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1114,21,31,'2026-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1115,21,31,'2025-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1116,21,31,'2025-12-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1117,21,31,'2025-10-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1118,24,31,'2024-04-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1119,24,31,'2024-06-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1120,24,31,'2024-02-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1121,24,31,'2024-05-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1122,24,31,'2024-05-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1123,24,31,'2024-05-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1124,24,31,'2024-05-31','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1125,24,31,'2024-04-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1126,24,31,'2024-06-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1127,24,31,'2024-05-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1128,25,31,'2026-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1129,25,31,'2026-04-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1130,25,31,'2026-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1131,25,31,'2026-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1132,25,31,'2026-05-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1133,25,31,'2026-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1134,25,31,'2026-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1135,25,31,'2026-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1136,25,31,'2026-06-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1137,25,31,'2026-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1138,25,31,'2026-06-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1139,25,31,'2026-04-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1140,3,51,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1141,3,51,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1142,3,51,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1143,8,51,'2026-09-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1144,8,51,'2026-09-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1145,8,51,'2026-09-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1146,12,51,'2025-01-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1147,12,51,'2024-11-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1148,12,51,'2024-09-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1149,12,51,'2024-11-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1150,12,51,'2025-01-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1151,16,51,'2025-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1152,16,51,'2025-12-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1153,16,51,'2025-10-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1154,16,51,'2025-10-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1155,16,51,'2025-11-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1156,16,51,'2026-01-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1157,16,51,'2025-10-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1158,16,51,'2025-11-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1159,28,51,'2023-10-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1160,28,51,'2023-10-31','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1161,28,51,'2023-11-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1162,28,51,'2023-12-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1163,28,51,'2024-01-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1164,10,9,'2026-09-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1165,10,9,'2026-10-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1166,10,9,'2026-10-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1167,10,9,'2026-09-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1168,27,9,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1169,27,9,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1170,27,9,'2026-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1171,27,9,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1172,27,9,'2026-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1173,8,29,'2026-09-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1174,8,29,'2026-10-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1175,11,29,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1176,25,29,'2026-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1177,25,29,'2026-04-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1178,25,29,'2026-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1179,25,29,'2026-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1180,25,29,'2026-05-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1181,25,29,'2026-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1182,25,29,'2026-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1183,25,29,'2026-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1184,25,29,'2026-06-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1185,25,29,'2026-03-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1186,25,29,'2026-04-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1187,12,49,'2025-01-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1188,12,49,'2024-11-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1189,12,49,'2024-09-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1190,12,49,'2024-11-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1191,18,49,'2026-03-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1192,18,49,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1193,18,49,'2026-02-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1194,18,49,'2026-02-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1195,18,49,'2026-03-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1196,18,49,'2026-02-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1197,18,49,'2026-06-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1198,25,49,'2026-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1199,25,49,'2026-04-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1200,25,49,'2026-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1201,25,49,'2026-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1202,25,49,'2026-05-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1203,25,49,'2026-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1204,25,49,'2026-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1205,25,49,'2026-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1206,25,49,'2026-06-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1207,25,49,'2026-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1208,25,49,'2026-06-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1209,25,49,'2026-03-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1210,4,19,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1211,4,19,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1212,4,19,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1213,4,19,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1214,4,19,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1215,4,19,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1216,6,19,'2026-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1217,6,19,'2026-10-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1218,6,19,'2026-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1219,6,19,'2026-10-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1220,6,19,'2026-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1221,6,19,'2026-11-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1222,10,19,'2026-09-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1223,10,19,'2026-10-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1224,10,19,'2026-10-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1225,10,19,'2026-09-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1226,20,19,'2024-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1227,20,19,'2024-05-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1228,20,19,'2024-06-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1229,20,19,'2024-03-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1230,20,19,'2024-05-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1231,20,19,'2024-05-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1232,25,19,'2026-02-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1233,25,19,'2026-04-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1234,25,19,'2026-03-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1235,25,19,'2026-04-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1236,25,19,'2026-06-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1237,25,19,'2026-02-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1238,25,19,'2026-06-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1239,25,19,'2026-03-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1240,25,19,'2026-04-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1241,2,39,'2026-09-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1242,2,39,'2026-09-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1243,2,39,'2026-10-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1244,26,39,'2024-01-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1245,26,39,'2024-01-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1246,26,39,'2023-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1247,26,39,'2023-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1248,26,39,'2023-11-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1249,26,39,'2023-12-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1250,26,39,'2023-12-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1251,26,39,'2023-12-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1252,26,39,'2024-01-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1253,14,59,'2025-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1254,14,59,'2024-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1255,14,59,'2024-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1256,14,59,'2024-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1257,17,59,'2025-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1258,17,59,'2025-02-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1259,17,59,'2025-02-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1260,17,59,'2025-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1261,17,59,'2025-03-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1262,17,59,'2025-04-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1263,17,59,'2025-04-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1264,4,16,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1265,4,16,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1266,4,16,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1267,4,16,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1268,4,16,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1269,4,16,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1270,4,16,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1271,5,16,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1272,5,16,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1273,5,16,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1274,5,16,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1275,5,16,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1276,5,16,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1277,5,16,'2026-10-27','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1278,5,16,'2026-11-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1279,19,16,'2026-04-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1280,19,16,'2026-05-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1281,21,16,'2025-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1282,21,16,'2025-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1283,21,16,'2025-09-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1284,21,16,'2025-10-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1285,21,16,'2026-01-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1286,21,16,'2025-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1287,21,16,'2025-11-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1288,21,16,'2025-12-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1289,21,16,'2025-11-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1290,21,16,'2025-11-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1291,21,16,'2025-12-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1292,21,16,'2026-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1293,21,16,'2025-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1294,21,16,'2025-12-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1295,21,16,'2025-10-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1296,24,16,'2024-04-05','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1297,24,16,'2024-06-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1298,24,16,'2024-02-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1299,24,16,'2024-05-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1300,24,16,'2024-05-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1301,24,16,'2024-05-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1302,24,16,'2024-05-31','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1303,24,16,'2024-03-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1304,24,16,'2024-05-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1305,28,16,'2023-11-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1306,28,16,'2023-12-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1307,28,16,'2024-01-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1308,28,16,'2023-12-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1309,1,36,'2026-09-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1310,1,36,'2026-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1311,3,36,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1312,3,36,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1313,3,36,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1314,29,36,'2023-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1315,18,56,'2026-03-10','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1316,18,56,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1317,18,56,'2026-02-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1318,18,56,'2026-02-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1319,18,56,'2026-03-24','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1320,18,56,'2026-03-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1321,18,56,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1322,4,18,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1323,4,18,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1324,4,18,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1325,4,18,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1326,4,18,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1327,4,18,'2026-09-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1328,4,18,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1329,11,18,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1330,1,38,'2026-09-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1331,1,38,'2026-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1332,10,38,'2026-09-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1333,10,38,'2026-10-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1334,10,38,'2026-10-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1335,10,38,'2026-10-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1336,21,38,'2025-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1337,21,38,'2025-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1338,21,38,'2025-09-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1339,21,38,'2025-10-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1340,21,38,'2026-01-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1341,21,38,'2025-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1342,21,38,'2025-10-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1343,21,38,'2025-11-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1344,21,38,'2025-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1345,21,38,'2025-11-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1346,21,38,'2025-12-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1347,21,38,'2025-09-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1348,21,38,'2025-12-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1349,21,38,'2025-10-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1350,12,6,'2024-11-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1351,12,6,'2024-09-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1352,12,6,'2024-11-22','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1353,12,6,'2025-01-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1354,12,6,'2024-11-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1355,15,26,'2025-05-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1356,15,26,'2025-02-14','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1357,15,26,'2025-02-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1358,15,26,'2025-05-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1359,29,46,'2023-10-21','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1360,11,7,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1361,11,7,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1362,6,27,'2026-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1363,6,27,'2026-10-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1364,6,27,'2026-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1365,6,27,'2026-10-23','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1366,6,27,'2026-11-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1367,6,27,'2026-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1368,6,27,'2026-10-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1369,6,27,'2026-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1370,6,27,'2026-11-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1371,5,47,'2026-09-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1372,5,47,'2026-10-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1373,5,47,'2026-11-03','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1374,5,47,'2026-09-29','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1375,5,47,'2026-10-13','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1376,5,47,'2026-10-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1377,5,47,'2026-09-08','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1378,14,47,'2025-01-06','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1379,14,47,'2024-09-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1380,14,47,'2024-12-30','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1381,14,47,'2024-12-09','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1382,26,47,'2024-01-01','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1383,26,47,'2024-01-15','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1384,26,47,'2023-09-25','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1385,26,47,'2023-09-11','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1386,26,47,'2023-11-20','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1387,26,47,'2023-12-04','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1388,26,47,'2023-09-18','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1389,26,47,'2023-10-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1390,27,47,'2026-04-28','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1391,27,47,'2026-04-07','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1392,27,47,'2026-05-12','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1393,27,47,'2026-06-16','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1394,27,47,'2026-03-17','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1395,27,47,'2026-06-02','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1396,27,47,'2026-05-19','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `attendances` VALUES (1397,27,47,'2026-05-26','present','DEMO 19.40 - simulated present','2026-12-18 12:35:59','2026-12-18 12:35:59',1);
INSERT INTO `activity_log` VALUES (1,NULL,'Demo 19.39','Exam ban review',6,2,'SV0041',NULL,'{"before":{"id":2,"enrollment_id":2,"midterm":"6.10","final":"4.00","total":"4.84","letter":"D","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:16:00","version":0,"student_id":41,"course_id":6,"enrolled_at":"2026-09-05","student_code":"SV0041"},"after":{"midterm":"6.10","final":null,"total":null,"letter":null,"version":1},"absent":4,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (2,NULL,'Demo 19.39','Exam ban review',6,9,'SV0004',NULL,'{"before":{"id":9,"enrollment_id":9,"midterm":"3.10","final":"7.00","total":"5.44","letter":"D","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:16:00","version":0,"student_id":4,"course_id":6,"enrolled_at":"2026-09-05","student_code":"SV0004"},"after":{"midterm":"3.10","final":null,"total":null,"letter":null,"version":1},"absent":4,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (3,NULL,'Demo 19.39','Exam ban review',1,10,'SV0022',NULL,'{"before":{"id":10,"enrollment_id":10,"midterm":"5.50","final":"6.00","total":"5.80","letter":"C","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:33:45","version":0,"student_id":22,"course_id":1,"enrolled_at":"2026-09-05","student_code":"SV0022"},"after":{"midterm":"5.50","final":null,"total":null,"letter":null,"version":1},"absent":2,"sessions":5,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (4,NULL,'Demo 19.39','Exam ban review',4,17,'SV0034',NULL,'{"before":{"id":17,"enrollment_id":17,"midterm":"7.60","final":"9.00","total":"8.44","letter":"B","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:29:48","version":0,"student_id":34,"course_id":4,"enrolled_at":"2026-09-05","student_code":"SV0034"},"after":{"midterm":"7.60","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":11,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (5,NULL,'Demo 19.39','Exam ban review',5,24,'SV0022',NULL,'{"before":{"id":24,"enrollment_id":24,"midterm":"8.40","final":"8.00","total":"8.16","letter":"B","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:24:14","version":0,"student_id":22,"course_id":5,"enrolled_at":"2026-09-05","student_code":"SV0022"},"after":{"midterm":"8.40","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (6,NULL,'Demo 19.39','Exam ban review',2,29,'SV0003',NULL,'{"before":{"id":29,"enrollment_id":29,"midterm":"8.70","final":"9.00","total":"8.88","letter":"A","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:11:09","version":0,"student_id":3,"course_id":2,"enrolled_at":"2026-09-05","student_code":"SV0003"},"after":{"midterm":"8.70","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":7,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (7,NULL,'Demo 19.39','Exam ban review',4,33,'SV0025',NULL,'{"before":{"id":33,"enrollment_id":33,"midterm":"8.80","final":"8.00","total":"8.32","letter":"B","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:29:48","version":0,"student_id":25,"course_id":4,"enrolled_at":"2026-09-05","student_code":"SV0025"},"after":{"midterm":"8.80","final":null,"total":null,"letter":null,"version":1},"absent":4,"sessions":11,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (8,NULL,'Demo 19.39','Exam ban review',1,37,'SV0035',NULL,'{"before":{"id":37,"enrollment_id":37,"midterm":"3.40","final":"4.00","total":"3.76","letter":"F","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:33:45","version":0,"student_id":35,"course_id":1,"enrolled_at":"2026-09-05","student_code":"SV0035"},"after":{"midterm":"3.40","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":5,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (9,NULL,'Demo 19.39','Exam ban review',6,44,'SV0019',NULL,'{"before":{"id":44,"enrollment_id":44,"midterm":"9.20","final":"8.00","total":"8.48","letter":"B","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:16:00","version":0,"student_id":19,"course_id":6,"enrolled_at":"2026-09-05","student_code":"SV0019"},"after":{"midterm":"9.20","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (10,NULL,'Demo 19.39','Exam ban review',6,45,'SV0033',NULL,'{"before":{"id":45,"enrollment_id":45,"midterm":"5.00","final":"7.00","total":"6.20","letter":"C","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:16:00","version":0,"student_id":33,"course_id":6,"enrolled_at":"2026-09-05","student_code":"SV0033"},"after":{"midterm":"5.00","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (11,NULL,'Demo 19.39','Exam ban review',3,51,'SV0031',NULL,'{"before":{"id":51,"enrollment_id":51,"midterm":"6.80","final":"9.40","total":"8.36","letter":"B","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-01 05:59:40","version":0,"student_id":31,"course_id":3,"enrolled_at":"2026-09-05","student_code":"SV0031"},"after":{"midterm":"6.80","final":null,"total":null,"letter":null,"version":1},"absent":2,"sessions":5,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (12,NULL,'Demo 19.39','Exam ban review',5,52,'SV0005',NULL,'{"before":{"id":52,"enrollment_id":52,"midterm":"4.60","final":"5.00","total":"4.84","letter":"D","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:24:14","version":0,"student_id":5,"course_id":5,"enrolled_at":"2026-09-05","student_code":"SV0005"},"after":{"midterm":"4.60","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (13,NULL,'Demo 19.39','Exam ban review',6,58,'SV0021',NULL,'{"before":{"id":58,"enrollment_id":58,"midterm":"6.10","final":"4.00","total":"4.84","letter":"D","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:16:00","version":0,"student_id":21,"course_id":6,"enrolled_at":"2026-09-05","student_code":"SV0021"},"after":{"midterm":"6.10","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (14,NULL,'Demo 19.39','Exam ban review',2,59,'SV0010',NULL,'{"before":{"id":59,"enrollment_id":59,"midterm":"9.70","final":"8.00","total":"8.68","letter":"A","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:11:09","version":0,"student_id":10,"course_id":2,"enrolled_at":"2026-09-05","student_code":"SV0010"},"after":{"midterm":"9.70","final":null,"total":null,"letter":null,"version":1},"absent":2,"sessions":7,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (15,NULL,'Demo 19.39','Exam ban review',6,63,'SV0008',NULL,'{"before":{"id":63,"enrollment_id":63,"midterm":"5.90","final":"5.00","total":"5.36","letter":"D","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:16:00","version":0,"student_id":8,"course_id":6,"enrolled_at":"2026-09-05","student_code":"SV0008"},"after":{"midterm":"5.90","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (16,NULL,'Demo 19.39','Exam ban review',1,64,'SV0038',NULL,'{"before":{"id":64,"enrollment_id":64,"midterm":"3.50","final":"8.00","total":"6.20","letter":"C","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:33:45","version":0,"student_id":38,"course_id":1,"enrolled_at":"2026-09-05","student_code":"SV0038"},"after":{"midterm":"3.50","final":null,"total":null,"letter":null,"version":1},"absent":2,"sessions":5,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (17,NULL,'Demo 19.39','Exam ban review',5,68,'SV0014',NULL,'{"before":{"id":68,"enrollment_id":68,"midterm":"3.30","final":"5.00","total":"4.32","letter":"D","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:24:14","version":0,"student_id":14,"course_id":5,"enrolled_at":"2026-09-05","student_code":"SV0014"},"after":{"midterm":"3.30","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (18,NULL,'Demo 19.39','Exam ban review',2,72,'SV0039',NULL,'{"before":{"id":72,"enrollment_id":72,"midterm":"3.30","final":"8.00","total":"6.12","letter":"C","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:11:09","version":0,"student_id":39,"course_id":2,"enrolled_at":"2026-09-05","student_code":"SV0039"},"after":{"midterm":"3.30","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":7,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (19,NULL,'Demo 19.39','Exam ban review',5,80,'SV0016',NULL,'{"before":{"id":80,"enrollment_id":80,"midterm":"9.50","final":"9.00","total":"9.20","letter":"A","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:24:14","version":0,"student_id":16,"course_id":5,"enrolled_at":"2026-09-05","student_code":"SV0016"},"after":{"midterm":"9.50","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (20,NULL,'Demo 19.39','Exam ban review',1,83,'SV0058',NULL,'{"before":{"id":83,"enrollment_id":83,"midterm":"4.10","final":"4.90","total":"4.58","letter":"D","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:33:45","version":0,"student_id":58,"course_id":1,"enrolled_at":"2026-09-05","student_code":"SV0058"},"after":{"midterm":"4.10","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":5,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (21,NULL,'Demo 19.39','Exam ban review',6,88,'SV0043',NULL,'{"before":{"id":88,"enrollment_id":88,"midterm":"6.30","final":"8.00","total":"7.32","letter":"B","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:16:00","version":0,"student_id":43,"course_id":6,"enrolled_at":"2026-09-05","student_code":"SV0043"},"after":{"midterm":"6.30","final":null,"total":null,"letter":null,"version":1},"absent":5,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (22,NULL,'Demo 19.39','Exam ban review',1,113,'SV0036',NULL,'{"before":{"id":113,"enrollment_id":113,"midterm":"9.70","final":"6.00","total":"7.48","letter":"B","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:33:45","version":0,"student_id":36,"course_id":1,"enrolled_at":"2026-09-05","student_code":"SV0036"},"after":{"midterm":"9.70","final":null,"total":null,"letter":null,"version":1},"absent":2,"sessions":5,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (23,NULL,'Demo 19.39','Exam ban review',6,115,'SV0054',NULL,'{"before":{"id":115,"enrollment_id":115,"midterm":"9.10","final":"5.00","total":"6.64","letter":"C","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:16:00","version":0,"student_id":54,"course_id":6,"enrolled_at":"2026-09-05","student_code":"SV0054"},"after":{"midterm":"9.10","final":null,"total":null,"letter":null,"version":1},"absent":4,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (24,NULL,'Demo 19.39','Exam ban review',6,117,'SV0027',NULL,'{"before":{"id":117,"enrollment_id":117,"midterm":"8.50","final":"2.60","total":"4.96","letter":"D","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:16:00","version":0,"student_id":27,"course_id":6,"enrolled_at":"2026-09-05","student_code":"SV0027"},"after":{"midterm":"8.50","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (25,NULL,'Demo 19.39','Exam ban review',5,126,'SV0017',NULL,'{"before":{"id":126,"enrollment_id":126,"midterm":"6.40","final":"8.00","total":"7.36","letter":"B","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:24:14","version":0,"student_id":17,"course_id":5,"enrolled_at":"2026-09-05","student_code":"SV0017"},"after":{"midterm":"6.40","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (26,NULL,'Demo 19.39','Exam ban review',5,130,'SV0041',NULL,'{"before":{"id":130,"enrollment_id":130,"midterm":"7.60","final":"8.00","total":"7.84","letter":"B","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:24:14","version":0,"student_id":41,"course_id":5,"enrolled_at":"2026-09-05","student_code":"SV0041"},"after":{"midterm":"7.60","final":null,"total":null,"letter":null,"version":1},"absent":3,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (27,NULL,'Demo 19.39','Exam ban review',5,138,'SV0047',NULL,'{"before":{"id":138,"enrollment_id":138,"midterm":"5.80","final":"6.00","total":"5.92","letter":"C","created_at":"2026-10-01 01:00:00","updated_at":"2026-11-04 10:24:14","version":0,"student_id":47,"course_id":5,"enrolled_at":"2026-09-05","student_code":"SV0047"},"after":{"midterm":"5.80","final":null,"total":null,"letter":null,"version":1},"absent":4,"sessions":13,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `activity_log` VALUES (28,NULL,'Demo 19.39','Exam ban review',6,157,'DEMO-X61',NULL,'{"before":{"id":157,"enrollment_id":157,"midterm":"6.00","final":"7.00","total":"6.60","letter":"C","created_at":"2026-10-28 07:51:08","updated_at":"2026-11-04 10:16:00","version":0,"student_id":61,"course_id":6,"enrolled_at":"2026-10-28","student_code":"DEMO-X61"},"after":{"midterm":"6.00","final":null,"total":null,"letter":null,"version":1},"absent":4,"sessions":6,"reason":"Demo exam ban confirmed"}','2026-12-18 12:31:40');
INSERT INTO `categories` VALUES (1,'Announcements','announcements','Official announcements from the school','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (2,'Admissions','admissions','Admission information for all programs','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (3,'Scholarships','scholarships','Scholarships and financial support','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (4,'Scientific research','research','Research activities','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (5,'Student life','student-life','Movements and clubs','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (6,'Careers','careers','Internship and job opportunities','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (7,'Study tips','study-tips','Study experience and tips','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (8,'Events','events','Highlight events at the school','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (9,'International cooperation','international','Exchange and international cooperation','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (10,'Library','library','Library resources and services','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (11,'Training','training','Programs and training regulations','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (12,'Science and technology','technology','Technology and innovation','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (13,'Sports','sports','Tournaments and sports activities','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (14,'Arts and culture','arts-culture','Performances and cultural activities','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (15,'Volunteering','volunteering','Community volunteer programs','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (16,'Alumni','alumni','Alumni connections','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (17,'Soft skills','soft-skills','Skills development for students','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (18,'Industry partners','industry','Partnerships with employers','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (19,'IT news','it-news','News from the IT field','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (20,'Teachers'' corner','teacher-corner','Sharing from teachers','2026-10-01 01:00:00','2026-10-01 01:00:00');
INSERT INTO `categories` VALUES (22,'Demo campus','demo-campus','Recruiter walkthrough content','2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `posts` VALUES (1,'Midterm exam schedule for semester 1','Latest update: Midterm exam schedule for semester 1. Information for all students and teachers at the school.','Midterm exam schedule for semester 1\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Midterm exam schedule for semester 1" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-1.svg',5,1,45,386,'2026-09-22 20:22:42','2026-11-01 06:21:18');
INSERT INTO `posts` VALUES (2,'Guide to online course registration','Latest update: Guide to online course registration. Information for all students and teachers at the school.','Guide to online course registration\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Guide to online course registration" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-2.svg',2,2,21,2493,'2026-09-15 19:00:19','2026-09-15 19:00:19');
INSERT INTO `posts` VALUES (3,'Study encouragement scholarships for 2026','Latest update: Study encouragement scholarships for 2026. Information for all students and teachers at the school.','Study encouragement scholarships for 2026\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Study encouragement scholarships for 2026" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-3.svg',5,3,53,1475,'2026-08-31 01:13:08','2026-08-31 01:13:08');
INSERT INTO `posts` VALUES (4,'Career workshop for Information Technology','Latest update: Career workshop for Information Technology. Information for all students and teachers at the school.','Career workshop for Information Technology\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Career workshop for Information Technology" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-4.svg',5,4,60,2063,'2026-09-28 00:16:45','2026-09-28 00:16:45');
INSERT INTO `posts` VALUES (5,'Student scientific research competition','Latest update: Student scientific research competition. Information for all students and teachers at the school.','Student scientific research competition\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Student scientific research competition" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-5.svg',2,5,148,2660,'2026-09-08 15:36:46','2026-11-17 01:51:29');
INSERT INTO `posts` VALUES (7,'Employer recruitment fair','Latest update: Employer recruitment fair. Information for all students and teachers at the school.','Employer recruitment fair\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Employer recruitment fair" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-7.svg',5,1,8,2351,'2026-08-24 23:00:53','2026-11-17 02:27:35');
INSERT INTO `posts` VALUES (8,'Tips for mastering Data Structures','Latest update: Tips for mastering Data Structures. Information for all students and teachers at the school.','Tips for mastering Data Structures\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Tips for mastering Data Structures" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-8.svg',5,2,10,1884,'2026-09-29 19:38:14','2026-11-18 03:56:55');
INSERT INTO `posts` VALUES (9,'Time management skills for students','Latest update: Time management skills for students. Information for all students and teachers at the school.','Time management skills for students\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Time management skills for students" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-9.svg',1,3,5,1812,'2026-09-19 03:10:38','2026-09-19 03:10:38');
INSERT INTO `posts` VALUES (10,'Programming club is recruiting new members','Latest update: Programming club is recruiting new members. Information for all students and teachers at the school.','Programming club is recruiting new members\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Programming club is recruiting new members" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-10.svg',1,4,46,4456,'2026-09-23 03:47:35','2026-09-23 03:47:35');
INSERT INTO `posts` VALUES (11,'Opening ceremony of the 2026-2027 academic year','Latest update: Opening ceremony of the 2026-2027 academic year. Information for all students and teachers at the school.','Opening ceremony of the 2026-2027 academic year\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Opening ceremony of the 2026-2027 academic year" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-11.svg',5,5,39,1867,'2026-09-21 11:43:52','2026-09-21 11:43:52');
INSERT INTO `posts` VALUES (12,'How to write a standout CV for internships','Latest update: How to write a standout CV for internships. Information for all students and teachers at the school.','How to write a standout CV for internships\r\n\r\nThis is the full content of the post. The school is pleased to share information about "How to write a standout CV for internships" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-12.svg',5,6,19,4445,'2026-09-10 11:36:51','2026-09-10 11:36:51');
INSERT INTO `posts` VALUES (13,'How to look up your grades and transcript','Latest update: How to look up your grades and transcript. Information for all students and teachers at the school.','How to look up your grades and transcript\r\n\r\nThis is the full content of the post. The school is pleased to share information about "How to look up your grades and transcript" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-13.svg',4,1,44,1281,'2026-08-24 18:19:14','2026-11-01 06:21:21');
INSERT INTO `posts` VALUES (14,'University-wide student football tournament','Latest update: University-wide student football tournament. Information for all students and teachers at the school.','University-wide student football tournament\r\n\r\nThis is the full content of the post. The school is pleased to share information about "University-wide student football tournament" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-14.svg',5,2,52,4315,'2026-09-14 08:09:45','2026-09-14 08:09:45');
INSERT INTO `posts` VALUES (15,'Basic graphic design workshop','Latest update: Basic graphic design workshop. Information for all students and teachers at the school.','Basic graphic design workshop\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Basic graphic design workshop" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-15.svg',5,3,89,4021,'2026-10-08 03:31:40','2026-11-05 12:46:33');
INSERT INTO `posts` VALUES (16,'Tuition waiver and reduction policy','Latest update: Tuition waiver and reduction policy. Information for all students and teachers at the school.','Tuition waiver and reduction policy\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Tuition waiver and reduction policy" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-16.svg',3,4,46,4078,'2026-08-12 02:01:35','2026-08-12 02:01:35');
INSERT INTO `posts` VALUES (17,'Effective exam revision strategies','Latest update: Effective exam revision strategies. Information for all students and teachers at the school.','Effective exam revision strategies\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Effective exam revision strategies" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-17.svg',2,5,172,3875,'2026-09-16 18:06:12','2026-11-17 02:50:53');
INSERT INTO `posts` VALUES (19,'Green Summer volunteer campaign','Latest update: Green Summer volunteer campaign. Information for all students and teachers at the school.','Green Summer volunteer campaign\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Green Summer volunteer campaign" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-19.svg',4,10,161,4975,'2026-09-26 19:28:20','2026-09-26 19:28:20');
INSERT INTO `posts` VALUES (20,'Grade entry guide for teachers','Latest update: Grade entry guide for teachers. Information for all students and teachers at the school.','Grade entry guide for teachers\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Grade entry guide for teachers" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-20.svg',2,16,94,2867,'2026-10-01 12:48:42','2026-11-18 03:56:51');
INSERT INTO `posts` VALUES (21,'National Day holiday (September 2) notice','Latest update: National Day holiday (September 2) notice. Information for all students and teachers at the school.','National Day holiday (September 2) notice\r\n\r\nThis is the full content of the post. The school is pleased to share information about "National Day holiday (September 2) notice" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-21.svg',3,15,129,2779,'2026-09-18 02:22:02','2026-11-16 09:12:00');
INSERT INTO `posts` VALUES (22,'Recruiting media collaborators','Latest update: Recruiting media collaborators. Information for all students and teachers at the school.','Recruiting media collaborators\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Recruiting media collaborators" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-22.svg',3,8,74,3754,'2026-09-13 16:09:32','2026-09-13 16:09:32');
INSERT INTO `posts` VALUES (23,'Programming languages worth learning in 2026','Latest update: Programming languages worth learning in 2026. Information for all students and teachers at the school.','Programming languages worth learning in 2026\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Programming languages worth learning in 2026" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-23.svg',3,13,67,1516,'2026-09-16 07:24:51','2026-09-16 07:24:51');
INSERT INTO `posts` VALUES (24,'Student management system maintenance schedule','Latest update: Student management system maintenance schedule. Information for all students and teachers at the school.','Student management system maintenance schedule\r\n\r\nThis is the full content of the post. The school is pleased to share information about "Student management system maintenance schedule" with all students and teachers. Please follow along to stay up to date.\r\n\r\nStudents should pay attention to the time, place and any accompanying requirements. If you have any questions, please contact the Academic Affairs office or your homeroom teacher for guidance.\r\n\r\nThank you, and we wish you success in your studies and work.','uploads/posts/illus-24.svg',4,20,52,4502,'2026-09-29 10:01:11','2026-11-16 09:52:47');
INSERT INTO `posts` VALUES (27,'Demo: explore the student management portal','A practice article for editing, comments, likes and shared links.','Welcome to the demo campus. Admins can manage sample content. Teachers can use DEMO course sections to enter grades and attendance. Students can review results and register for Portfolio project lab. Use this article to try comments and likes.','uploads/posts/illus-1.svg',1,22,0,2,'2026-11-17 03:10:07','2026-11-17 03:27:38');
INSERT INTO `post_likes` VALUES (6,20,'2026-11-18 04:56:51');
INSERT INTO `post_likes` VALUES (17,17,'2026-11-17 08:58:20');
INSERT INTO `comments` VALUES (3,21,NULL,'Bui Ngoc Mai','I hope to see more posts like this.','2026-09-30 16:55:20','2026-09-30 16:55:20');
INSERT INTO `comments` VALUES (4,19,NULL,'Dang Hoang Nam','The information is very timely.','2026-09-29 22:26:38','2026-09-29 22:26:38');
INSERT INTO `comments` VALUES (5,14,NULL,'Hoang Duc Thang','Great post, thanks to the author.','2026-09-17 15:23:01','2026-09-17 15:23:01');
INSERT INTO `comments` VALUES (6,12,NULL,'Pham Gia Huy','I read it carefully; the information is clear and easy to understand.','2026-09-17 20:15:11','2026-09-17 20:15:11');
INSERT INTO `comments` VALUES (7,7,NULL,'Nguyen Minh Anh','Where can I find more detailed information?','2026-10-10 19:49:40','2026-10-10 19:49:40');
INSERT INTO `comments` VALUES (8,23,NULL,'Le Thu Ha','The information is very timely.','2026-09-11 07:05:19','2026-09-11 07:05:19');
INSERT INTO `comments` VALUES (9,8,NULL,'Le Thu Ha','Where can I find more detailed information?','2026-09-15 18:54:44','2026-09-15 18:54:44');
INSERT INTO `comments` VALUES (10,10,NULL,'Pham Gia Huy','The information is very timely.','2026-10-10 20:42:42','2026-10-10 20:42:42');
INSERT INTO `comments` VALUES (11,20,NULL,'Dang Hoang Nam','I hope the school organizes more activities like this.','2026-10-01 20:38:16','2026-10-01 20:38:16');
INSERT INTO `comments` VALUES (12,20,NULL,'Nguyen Minh Anh','I hope the school organizes more activities like this.','2026-10-02 22:03:20','2026-10-02 22:03:20');
INSERT INTO `comments` VALUES (13,13,NULL,'Bui Ngoc Mai','Where can I find more detailed information?','2026-09-11 23:30:52','2026-09-11 23:30:52');
INSERT INTO `comments` VALUES (14,23,NULL,'Dang Hoang Nam','Where can I find more detailed information?','2026-09-08 22:02:37','2026-09-08 22:02:37');
INSERT INTO `comments` VALUES (16,13,NULL,'Dang Hoang Nam','This post is very helpful, thank you!','2026-09-08 18:07:41','2026-09-08 18:07:41');
INSERT INTO `comments` VALUES (17,16,NULL,'Tran Quoc Bao','I hope to see more posts like this.','2026-09-10 03:54:41','2026-09-10 03:54:41');
INSERT INTO `comments` VALUES (18,7,NULL,'Hoang Duc Thang','Where can I find more detailed information?','2026-09-14 10:57:44','2026-09-14 10:57:44');
INSERT INTO `comments` VALUES (20,3,NULL,'Dang Hoang Nam','Sharing this with my classmates.','2026-09-18 15:10:56','2026-09-18 15:10:56');
INSERT INTO `comments` VALUES (21,22,NULL,'Tran Quoc Bao','I hope to see more posts like this.','2026-09-23 21:28:43','2026-09-23 21:28:43');
INSERT INTO `comments` VALUES (22,7,NULL,'Pham Gia Huy','The information is very timely.','2026-10-05 21:53:47','2026-10-05 21:53:47');
INSERT INTO `comments` VALUES (23,21,NULL,'Pham Gia Huy','This post is very helpful, thank you!','2026-09-09 16:12:45','2026-09-09 16:12:45');
INSERT INTO `comments` VALUES (24,8,NULL,'Le Thu Ha','Sharing this with my classmates.','2026-10-02 11:42:04','2026-10-02 11:42:04');
INSERT INTO `comments` VALUES (25,4,NULL,'Hoang Duc Thang','Great post, thanks to the author.','2026-09-16 07:34:01','2026-09-16 07:34:01');
INSERT INTO `comments` VALUES (26,10,NULL,'Bui Ngoc Mai','This post is very helpful, thank you!','2026-10-05 11:37:09','2026-10-05 11:37:09');
INSERT INTO `comments` VALUES (27,21,NULL,'Nguyen Minh Anh','This post is very helpful, thank you!','2026-10-05 04:30:11','2026-10-05 04:30:11');
INSERT INTO `comments` VALUES (28,15,NULL,'Tran Quoc Bao','I hope to see more posts like this.','2026-09-03 14:02:41','2026-09-03 14:02:41');
INSERT INTO `comments` VALUES (29,12,NULL,'Bui Ngoc Mai','I read it carefully; the information is clear and easy to understand.','2026-09-07 18:41:51','2026-09-07 18:41:51');
INSERT INTO `comments` VALUES (30,4,NULL,'Vo Khanh Linh','The information is very timely.','2026-10-09 08:16:39','2026-10-09 08:16:39');
INSERT INTO `comments` VALUES (31,9,NULL,'Hoang Duc Thang','Sharing this with my classmates.','2026-09-10 14:49:47','2026-09-10 14:49:47');
INSERT INTO `comments` VALUES (32,13,NULL,'Hoang Duc Thang','The information is very timely.','2026-09-24 10:52:37','2026-09-24 10:52:37');
INSERT INTO `comments` VALUES (33,3,NULL,'Vo Khanh Linh','This post is very helpful, thank you!','2026-09-03 12:08:37','2026-09-03 12:08:37');
INSERT INTO `comments` VALUES (34,20,NULL,'Bui Ngoc Mai','Sharing this with my classmates.','2026-09-02 19:40:41','2026-09-02 19:40:41');
INSERT INTO `comments` VALUES (35,2,NULL,'Tran Quoc Bao','This post is very helpful, thank you!','2026-09-27 13:37:33','2026-09-27 13:37:33');
INSERT INTO `comments` VALUES (37,1,NULL,'Bui Ngoc Mai','I hope the school organizes more activities like this.','2026-09-23 04:04:37','2026-09-23 04:04:37');
INSERT INTO `comments` VALUES (39,7,NULL,'Nguyen Minh Anh','Where can I find more detailed information?','2026-09-21 04:17:01','2026-09-21 04:17:01');
INSERT INTO `comments` VALUES (40,4,NULL,'Hoang Duc Thang','I hope to see more posts like this.','2026-09-25 01:52:25','2026-09-25 01:52:25');
INSERT INTO `comments` VALUES (46,17,6,'Ngo Van Hung','Thank you for the campus update.','2026-11-17 02:43:08','2026-11-17 02:43:08');
INSERT INTO `comments` VALUES (49,27,6,'Ngo Van Hung','Demo comment: ready to explore the portal.','2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `comments` VALUES (50,27,31,'Pham Thu Quynh','Demo comment: ready to explore the portal.','2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `announcements` VALUES (1,'Midterm exam schedule','Details of the announcement: Midterm exam schedule. Please follow it and meet the deadlines.',1,'all','2026-08-31 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (2,'New semester course registration','Details of the announcement: New semester course registration. Please follow it and meet the deadlines.',4,'all','2026-09-01 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (3,'National Day holiday notice','Details of the announcement: National Day holiday notice. Please follow it and meet the deadlines.',2,'student','2026-09-02 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (4,'Study encouragement scholarships','Details of the announcement: Study encouragement scholarships. Please follow it and meet the deadlines.',1,'teacher','2026-09-03 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (5,'Homeroom teachers meeting','Details of the announcement: Homeroom teachers meeting. Please follow it and meet the deadlines.',3,'student','2026-09-04 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (6,'Semester 1 tuition payment','Details of the announcement: Semester 1 tuition payment. Please follow it and meet the deadlines.',4,'all','2026-09-05 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (7,'Teaching quality survey','Details of the announcement: Teaching quality survey. Please follow it and meet the deadlines.',3,'all','2026-09-06 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (8,'IT career workshop','Details of the announcement: IT career workshop. Please follow it and meet the deadlines.',5,'student','2026-09-07 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (9,'Training regulations update','Details of the announcement: Training regulations update. Please follow it and meet the deadlines.',3,'teacher','2026-09-08 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (10,'System maintenance schedule','Details of the announcement: System maintenance schedule. Please follow it and meet the deadlines.',4,'student','2026-09-09 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (11,'Student research competition','Details of the announcement: Student research competition. Please follow it and meet the deadlines.',2,'all','2026-09-10 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (12,'Classroom change notice','Details of the announcement: Classroom change notice. Please follow it and meet the deadlines.',4,'all','2026-09-11 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (13,'Graduation plan, round 2','Details of the announcement: Graduation plan, round 2. Please follow it and meet the deadlines.',3,'student','2026-09-12 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (14,'Collaborator recruitment','Details of the announcement: Collaborator recruitment. Please follow it and meet the deadlines.',4,'teacher','2026-09-13 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (15,'Vaccination schedule','Details of the announcement: Vaccination schedule. Please follow it and meet the deadlines.',5,'student','2026-09-14 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (16,'Grade entry guide','Details of the announcement: Grade entry guide. Please follow it and meet the deadlines.',5,'all','2026-09-15 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (17,'Student exchange program','Details of the announcement: Student exchange program. Please follow it and meet the deadlines.',3,'all','2026-09-16 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (18,'Retake exam schedule','Details of the announcement: Retake exam schedule. Please follow it and meet the deadlines.',2,'student','2026-09-17 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (19,'Opening ceremony notice','Details of the announcement: Opening ceremony notice. Please follow it and meet the deadlines.',5,'teacher','2026-09-18 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (20,'Semester wrap-up','Details of the announcement: Semester wrap-up. Please follow it and meet the deadlines.',1,'student','2026-09-19 17:00:00','2026-10-01 01:00:00');
INSERT INTO `announcements` VALUES (21,'Campus notice','Registration information for the demo semester.',1,'all','2026-11-17 03:00:25','2026-11-17 03:00:25');
INSERT INTO `announcements` VALUES (25,'Welcome to the interactive demo','Open Workspace. Course codes starting with DEMO are sample practice data. Try the features available to your role; changes are saved.',1,'all','2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `announcements` VALUES (26,'Demo: grade and take attendance','Open Workspace. Course codes starting with DEMO are sample practice data. Try the features available to your role; changes are saved.',1,'teacher','2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `announcements` VALUES (27,'Demo: try course registration','Open Workspace. Course codes starting with DEMO are sample practice data. Try the features available to your role; changes are saved.',1,'student','2026-11-17 03:10:07','2026-11-17 03:10:07');
INSERT INTO `contact_messages` VALUES (1,'Demo visitor 1','visitor1@mail.test',NULL,'Question about tuition','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-09-25 00:42:25','2026-09-25 00:42:25');
INSERT INTO `contact_messages` VALUES (2,'Demo visitor 2','visitor2@mail.test',NULL,'Request for a transcript','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-09-18 07:42:12','2026-09-18 07:42:12');
INSERT INTO `contact_messages` VALUES (3,'Demo visitor 3','visitor3@mail.test',NULL,'Student certificate request','Hello, I would like some additional information about the matter above. Thank you.',1,'2026-09-12 02:24:31','2026-09-12 02:24:31');
INSERT INTO `contact_messages` VALUES (4,'Demo visitor 4','visitor4@mail.test',NULL,'Admissions information','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-10-02 08:45:26','2026-10-02 08:45:26');
INSERT INTO `contact_messages` VALUES (5,'Demo visitor 5','visitor5@mail.test',NULL,'Request for a transcript','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-09-10 01:11:25','2026-09-10 01:11:25');
INSERT INTO `contact_messages` VALUES (6,'Demo visitor 6','visitor6@mail.test',NULL,'Student certificate request','Hello, I would like some additional information about the matter above. Thank you.',1,'2026-09-26 12:15:41','2026-09-26 12:15:41');
INSERT INTO `contact_messages` VALUES (7,'Demo visitor 7','visitor7@mail.test',NULL,'Question about tuition','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-10-03 14:12:09','2026-10-03 14:12:09');
INSERT INTO `contact_messages` VALUES (8,'Demo visitor 8','visitor8@mail.test',NULL,'Question about scholarships','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-09-28 05:22:23','2026-09-28 05:22:23');
INSERT INTO `contact_messages` VALUES (9,'Demo visitor 9','visitor9@mail.test',NULL,'Question about tuition','Hello, I would like some additional information about the matter above. Thank you.',1,'2026-09-15 16:39:39','2026-09-15 16:39:39');
INSERT INTO `contact_messages` VALUES (10,'Demo visitor 10','visitor10@mail.test',NULL,'Admissions information','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-09-30 01:04:30','2026-09-30 01:04:30');
INSERT INTO `contact_messages` VALUES (11,'Demo visitor 11','visitor11@mail.test',NULL,'Course registration','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-09-13 04:43:24','2026-09-13 04:43:24');
INSERT INTO `contact_messages` VALUES (12,'Demo visitor 12','visitor12@mail.test',NULL,'Question about scholarships','Hello, I would like some additional information about the matter above. Thank you.',1,'2026-09-18 11:51:29','2026-09-18 11:51:29');
INSERT INTO `contact_messages` VALUES (13,'Demo visitor 13','visitor13@mail.test',NULL,'Request for a transcript','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-10-06 01:24:05','2026-10-06 01:24:05');
INSERT INTO `contact_messages` VALUES (14,'Demo visitor 14','visitor14@mail.test',NULL,'Business partnership','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-09-30 20:18:04','2026-09-30 20:18:04');
INSERT INTO `contact_messages` VALUES (15,'Demo visitor 15','visitor15@mail.test',NULL,'Admissions information','Hello, I would like some additional information about the matter above. Thank you.',1,'2026-09-27 17:35:41','2026-09-27 17:35:41');
INSERT INTO `contact_messages` VALUES (16,'Demo visitor 16','visitor16@mail.test',NULL,'Request for a transcript','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-09-17 11:04:25','2026-09-17 11:04:25');
INSERT INTO `contact_messages` VALUES (17,'Demo visitor 17','visitor17@mail.test',NULL,'Admissions information','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-10-01 21:29:58','2026-10-01 21:29:58');
INSERT INTO `contact_messages` VALUES (18,'Demo visitor 18','visitor18@mail.test',NULL,'Admissions information','Hello, I would like some additional information about the matter above. Thank you.',1,'2026-09-12 05:11:45','2026-09-12 05:11:45');
INSERT INTO `contact_messages` VALUES (19,'Demo visitor 19','visitor19@mail.test',NULL,'Question about tuition','Hello, I would like some additional information about the matter above. Thank you.',0,'2026-09-20 09:58:40','2026-09-20 09:58:40');
INSERT INTO `contact_messages` VALUES (20,'Demo visitor 20','visitor20@mail.test',NULL,'Question about tuition','Hello, I would like some additional information about the matter above. Thank you.',1,'2026-10-05 12:49:27','2026-10-28 07:11:18');
INSERT INTO `contact_messages` VALUES (22,'Demo visitor 22','visitor22@mail.test',NULL,'Demo: request course information','Please share details about the software testing workshop.',0,'2026-11-17 03:10:07','2026-11-17 03:10:07');
COMMIT;
