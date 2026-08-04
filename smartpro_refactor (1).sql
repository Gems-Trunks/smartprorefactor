-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Aug 04, 2026 at 04:07 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `smartpro_refactor`
--

-- --------------------------------------------------------

--
-- Table structure for table `approvals`
--

CREATE TABLE `approvals` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `document_id` bigint(20) UNSIGNED NOT NULL,
  `approver_id` bigint(20) UNSIGNED NOT NULL,
  `decision` enum('approved','rejected') DEFAULT NULL,
  `comment` text DEFAULT NULL,
  `signed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `approvals`
--

INSERT INTO `approvals` (`id`, `document_id`, `approver_id`, `decision`, `comment`, `signed_at`, `created_at`, `updated_at`) VALUES
(171, 2037, 2, 'approved', NULL, '2026-07-21 13:30:34', '2026-07-21 13:30:34', '2026-07-21 13:30:34'),
(172, 2038, 2, 'approved', NULL, '2026-07-21 13:51:31', '2026-07-21 13:51:31', '2026-07-21 13:51:31'),
(173, 2039, 2, 'approved', NULL, '2026-07-21 14:43:20', '2026-07-21 14:43:20', '2026-07-21 14:43:20'),
(180, 2182, 2, 'approved', NULL, '2026-07-23 02:29:38', '2026-07-23 02:29:38', '2026-07-23 02:29:38'),
(265, 2182, 2, 'approved', NULL, '2026-07-24 08:30:30', '2026-07-24 08:30:30', '2026-07-24 08:30:30'),
(266, 3228, 2, 'approved', NULL, '2026-07-25 01:02:29', '2026-07-25 01:02:29', '2026-07-25 01:02:29'),
(267, 2183, 2, 'approved', NULL, '2026-07-25 01:08:16', '2026-07-25 01:08:16', '2026-07-25 01:08:16'),
(268, 3229, 3, 'approved', NULL, '2026-07-25 01:17:04', '2026-07-25 01:17:04', '2026-07-25 01:17:04'),
(276, 3233, 22, 'approved', NULL, '2026-07-25 04:15:23', '2026-07-25 04:15:23', '2026-07-25 04:15:23'),
(307, 3232, 2, 'approved', NULL, '2026-07-31 04:09:05', '2026-07-31 04:09:05', '2026-07-31 04:09:05'),
(332, 4383, 2, 'approved', NULL, '2026-08-01 02:41:49', '2026-08-01 02:41:49', '2026-08-01 02:41:49'),
(333, 3952, 2, 'approved', NULL, '2026-08-01 02:53:25', '2026-08-01 02:53:25', '2026-08-01 02:53:25'),
(340, 4815, 2, 'approved', NULL, '2026-08-01 06:15:06', '2026-08-01 06:15:06', '2026-08-01 06:15:06'),
(401, 5247, 2, 'approved', NULL, '2026-08-03 03:17:02', '2026-08-03 03:17:02', '2026-08-03 03:17:02'),
(444, 4728, 2, 'approved', NULL, '2026-08-03 08:19:26', '2026-08-03 08:19:26', '2026-08-03 08:19:26'),
(548, 8536, 3, 'approved', NULL, '2026-08-04 01:34:29', '2026-08-04 01:34:29', '2026-08-04 01:34:29'),
(570, 8910, 3, 'approved', NULL, '2026-08-04 02:01:08', '2026-08-04 02:01:08', '2026-08-04 02:01:08');

-- --------------------------------------------------------

--
-- Table structure for table `attachments`
--

CREATE TABLE `attachments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `document_id` bigint(20) UNSIGNED NOT NULL,
  `section_key` varchar(255) DEFAULT NULL,
  `path` varchar(255) NOT NULL,
  `original_name` varchar(255) DEFAULT NULL,
  `mime` varchar(255) DEFAULT NULL,
  `size` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `attachments`
--

INSERT INTO `attachments` (`id`, `document_id`, `section_key`, `path`, `original_name`, `mime`, `size`, `created_at`, `updated_at`) VALUES
(67, 2183, 'lampiran', 'lampiran/ICTMD/SOP/img_6a615a5f085e0.png', 'logo-webicon.png', 'image/png', 285193, '2026-07-23 00:03:44', '2026-07-23 00:03:44'),
(96, 3232, 'lampiran', 'lampiran/SHE/SOP/img_6a6420e392443.png', 'BXFYmN5KLwB2P6LZ8GH1F2D7iDfzvrDiVKytQ4qp.png', 'image/png', 82266, '2026-07-25 02:35:16', '2026-07-25 02:35:16'),
(111, 3952, 'lampiran', 'lampiran/ICTMD/SOP/img_6a67f9a2bebf6.png', 'logo-webicon.png', 'image/png', 285193, '2026-07-28 00:36:51', '2026-07-28 00:36:51');

-- --------------------------------------------------------

--
-- Table structure for table `attachment_comments`
--

CREATE TABLE `attachment_comments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `attachment_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `comment` text NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `document_id` bigint(20) UNSIGNED DEFAULT NULL,
  `action` varchar(255) NOT NULL,
  `meta_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta_json`)),
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `audit_logs`
--

INSERT INTO `audit_logs` (`id`, `user_id`, `document_id`, `action`, `meta_json`, `ip_address`, `created_at`) VALUES
(303, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:04:45'),
(432, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 03:11:52'),
(433, 1, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:12:10'),
(434, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:19:55'),
(435, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:19:56'),
(436, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:22:58'),
(437, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:22:59'),
(438, 679, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:23:13'),
(439, 679, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:23:14'),
(440, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:23:28'),
(441, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:23:29'),
(442, 4, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:23:43'),
(443, 4, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:23:44'),
(444, 2, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:23:58'),
(445, 2, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:23:59'),
(446, 6, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:24:13'),
(447, 6, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:24:14'),
(448, 1, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:24:27'),
(449, 1, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:24:28'),
(450, 1, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:25:10'),
(451, 1, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:25:11'),
(452, 1, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 03:28:15'),
(581, NULL, NULL, 'user.register', '{\"user_id\":892,\"department_id\":\"5\"}', '127.0.0.1', '2026-07-31 03:31:05'),
(582, 892, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 03:31:09'),
(583, 1, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:31:13'),
(712, 1, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 03:45:28'),
(713, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 03:46:50'),
(714, 5, 4383, 'document.create', '{\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"type\":\"SOP\",\"department\":\"ICTMD\"}', '127.0.0.1', '2026-07-31 03:47:34'),
(715, 5, 4383, 'document.submit', '{\"status\":\"waiting_for_review\",\"round\":0}', '127.0.0.1', '2026-07-31 04:02:30'),
(716, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 04:02:48'),
(717, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 04:02:52'),
(718, 3, 4383, 'document.review_start', NULL, '127.0.0.1', '2026-07-31 04:03:37'),
(719, 3, 4383, 'document.ai_review', '{\"findings\":3}', '127.0.0.1', '2026-07-31 04:03:54'),
(720, 3, 4383, 'document.review_approve', NULL, '127.0.0.1', '2026-07-31 04:04:21'),
(721, 3, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 04:04:24'),
(722, 2, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 04:04:29'),
(723, 2, 3232, 'document.approve', '{\"status\":\"published\",\"doc_number_final\":\"PPA-ADRO-SOP-SHE-01\"}', '127.0.0.1', '2026-07-31 04:09:05'),
(724, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 04:20:21'),
(725, 2, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 04:21:16'),
(726, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 04:21:19'),
(855, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 05:04:07'),
(856, 2, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 05:04:09'),
(857, 2, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 05:04:27'),
(858, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 05:04:31'),
(859, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-07-31 06:54:56'),
(860, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-07-31 06:55:01'),
(1117, 1, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-01 00:40:44'),
(1246, 5, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:40:39'),
(1247, 5, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 02:40:53'),
(1248, 3, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:41:06'),
(1249, 3, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 02:41:28'),
(1250, 2, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:41:35'),
(1251, 2, 4383, 'document.approve', '{\"status\":\"published\",\"doc_number_final\":\"PPA-ADRO-SOP-ICTMD-01\"}', '10.7.110.105', '2026-08-01 02:41:49'),
(1252, 2, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 02:41:54'),
(1253, 3, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:42:02'),
(1254, 3, 4728, 'document.request_revision', '{\"from_document_id\":4383,\"no_revisi\":1}', '10.7.110.105', '2026-08-01 02:44:22'),
(1255, 3, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 02:46:26'),
(1256, 5, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:46:34'),
(1257, 5, 4728, 'document.submit', '{\"status\":\"waiting_for_review\",\"round\":0}', '10.7.110.105', '2026-08-01 02:48:03'),
(1258, 5, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 02:48:06'),
(1259, 3, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:48:12'),
(1260, 3, 4728, 'document.review_start', NULL, '10.7.110.105', '2026-08-01 02:48:17'),
(1261, 3, 4728, 'document.review_approve', NULL, '10.7.110.105', '2026-08-01 02:48:21'),
(1262, 3, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 02:48:27'),
(1263, 2, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:48:35'),
(1264, 2, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 02:50:11'),
(1265, 5, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:50:53'),
(1266, 3, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:51:21'),
(1267, 5, 3952, 'document.submit', '{\"status\":\"waiting_for_review\",\"round\":0}', '10.7.110.105', '2026-08-01 02:52:37'),
(1268, 3, 3952, 'document.review_start', NULL, '10.7.110.105', '2026-08-01 02:52:46'),
(1269, 3, 3952, 'document.review_approve', NULL, '10.7.110.105', '2026-08-01 02:52:51'),
(1270, 3, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 02:52:56'),
(1271, 2, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 02:53:02'),
(1272, 2, 3952, 'document.approve', '{\"status\":\"published\",\"doc_number_final\":\"PPA-ADRO-SOP-ICTMD-02\"}', '10.7.110.105', '2026-08-01 02:53:25'),
(1401, 3, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 06:08:59'),
(1402, 3, 4815, 'document.request_revision', '{\"from_document_id\":3952,\"no_revisi\":1}', '10.7.110.105', '2026-08-01 06:09:24'),
(1403, 3, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 06:09:28'),
(1404, 5, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 06:09:36'),
(1405, 5, 4815, 'document.submit', '{\"status\":\"waiting_for_review\",\"round\":0}', '10.7.110.105', '2026-08-01 06:11:03'),
(1406, 5, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 06:11:07'),
(1407, 3, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 06:11:15'),
(1408, 3, 4815, 'document.review_start', NULL, '10.7.110.105', '2026-08-01 06:11:29'),
(1409, 3, 4815, 'document.ai_review', '{\"findings\":3}', '10.7.110.105', '2026-08-01 06:11:42'),
(1410, 3, 4815, 'document.review_reject', '{\"annotations\":2,\"ai_adopted\":2}', '10.7.110.105', '2026-08-01 06:13:05'),
(1411, 3, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 06:13:08'),
(1412, 5, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 06:13:16'),
(1413, 5, 4815, 'document.submit', '{\"status\":\"waiting_for_review\",\"round\":1}', '10.7.110.105', '2026-08-01 06:14:10'),
(1414, 5, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 06:14:13'),
(1415, 3, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 06:14:22'),
(1416, 3, 4815, 'document.review_start', NULL, '10.7.110.105', '2026-08-01 06:14:27'),
(1417, 3, 4815, 'document.review_approve', NULL, '10.7.110.105', '2026-08-01 06:14:32'),
(1418, 3, NULL, 'user.logout', NULL, '10.7.110.105', '2026-08-01 06:14:35'),
(1419, 2, NULL, 'user.login', NULL, '10.7.110.105', '2026-08-01 06:14:45'),
(1420, 2, 4815, 'document.approve', '{\"status\":\"published\",\"doc_number_final\":\"PPA-ADRO-SOP-ICTMD-10\"}', '10.7.110.105', '2026-08-01 06:15:06'),
(1929, 1294, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 00:08:23'),
(1930, 3, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 00:08:25'),
(1931, 5, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 00:08:26'),
(1932, 2, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 00:08:27'),
(1933, 5, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 00:16:37'),
(2078, 1, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 00:28:57'),
(2079, 5, 5246, 'document.create', '{\"doc_number\":\"PPA-ADRO-SOP-ICTMD-03\",\"type\":\"SOP\",\"department\":\"ICTMD\"}', '10.7.110.100', '2026-08-03 01:11:35'),
(2080, 5, 5247, 'document.create', '{\"doc_number\":\"PPA-ADRO-SOP-ICTMD-06\",\"type\":\"SOP\",\"department\":\"ICTMD\"}', '10.7.110.100', '2026-08-03 01:11:35'),
(2081, 5, 5247, 'document.submit', '{\"status\":\"waiting_for_review\",\"round\":0}', '10.7.110.100', '2026-08-03 01:12:31'),
(2082, 5, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 01:12:35'),
(2083, 3, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 01:12:44'),
(2084, 3, 5247, 'document.review_start', NULL, '10.7.110.100', '2026-08-03 01:12:51'),
(2085, 3, 5247, 'document.ai_review', '{\"findings\":3}', '10.7.110.100', '2026-08-03 01:13:00'),
(2086, 3, 5247, 'document.review_approve', '{\"lanjut_ke\":\"md\"}', '10.7.110.100', '2026-08-03 01:13:17'),
(2087, 3, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 01:13:20'),
(2088, 1294, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 01:13:44'),
(2089, 1294, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 01:16:43'),
(2090, 5, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 01:16:49'),
(2091, 5, 5246, 'document.delete', NULL, '10.7.110.100', '2026-08-03 01:17:43'),
(2092, 5, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 01:35:21'),
(2093, 3, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 01:35:52'),
(2094, 3, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 01:41:36'),
(2095, 1, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 01:41:44'),
(2096, 1, NULL, 'user.md_ai_toggle', '{\"user\":\"MD-0001\",\"ai_aktif\":false}', '10.7.110.100', '2026-08-03 01:42:19'),
(2097, 1, NULL, 'user.md_ai_toggle', '{\"user\":\"MD-0001\",\"ai_aktif\":true}', '10.7.110.100', '2026-08-03 01:42:24'),
(2098, 1294, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 01:44:32'),
(2503, 1, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 02:23:23'),
(2504, 5, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 02:24:09'),
(2505, 5, 5506, 'document.create', '{\"doc_number\":\"PPA-ADRO-JSA-ICTMD-01\",\"type\":\"JSA\",\"department\":\"ICTMD\"}', '10.7.110.100', '2026-08-03 02:24:17'),
(2908, 1294, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 02:39:43'),
(2909, 1, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 02:40:03'),
(2910, 1, NULL, 'user.md_ai_toggle', '{\"user\":\"MD-0001\",\"ai_aktif\":false}', '10.7.110.100', '2026-08-03 02:40:04'),
(2911, 1, NULL, 'user.md_ai_toggle', '{\"user\":\"MD-0001\",\"ai_aktif\":true}', '10.7.110.100', '2026-08-03 02:40:59'),
(2912, 3, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 02:41:01'),
(3185, 1294, 5247, 'document.md_ai_review', '{\"fokus\":\"penulisan\",\"findings\":3}', '10.7.110.100', '2026-08-03 02:59:32'),
(3186, 5, 5941, 'document.create', '{\"doc_number\":\"PPA-ADRO-SOP-ICTMD-07\",\"type\":\"SOP\",\"department\":\"ICTMD\"}', '10.7.110.100', '2026-08-03 03:13:53'),
(3187, 5, 5941, 'document.submit', '{\"status\":\"waiting_for_review\",\"round\":0}', '10.7.110.100', '2026-08-03 03:14:25'),
(3188, 5, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 03:14:28'),
(3189, 3, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 03:14:32'),
(3190, 3, 5941, 'document.review_start', NULL, '10.7.110.100', '2026-08-03 03:14:41'),
(3191, 3, 5941, 'document.review_approve', '{\"lanjut_ke\":\"md\"}', '10.7.110.100', '2026-08-03 03:14:47'),
(3192, 3, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 03:14:51'),
(3193, 1294, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 03:14:57'),
(3194, 1294, 5247, 'document.md_ai_review', '{\"fokus\":\"penulisan\",\"findings\":3}', '10.7.110.100', '2026-08-03 03:15:44'),
(3195, 1294, 5941, 'document.md_ai_review', '{\"fokus\":\"penulisan\",\"findings\":6}', '10.7.110.100', '2026-08-03 03:16:09'),
(3196, 1294, 5247, 'document.md_approve', NULL, '10.7.110.100', '2026-08-03 03:16:38'),
(3197, 1294, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 03:16:42'),
(3198, 2, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 03:16:52'),
(3199, 2, 5247, 'document.approve', '{\"status\":\"published\",\"doc_number_final\":\"PPA-ADRO-SOP-ICTMD-03\"}', '10.7.110.100', '2026-08-03 03:17:02'),
(3251, 2, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 06:29:08'),
(3575, 6, 4383, 'feedback.create', '{\"feedback_number\":\"MSK-2026-0001\"}', '127.0.0.1', '2026-08-03 06:38:40'),
(3917, 2, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 06:58:39'),
(3918, 1, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 06:58:46'),
(4399, 1, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 07:37:09'),
(4400, 5, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 07:37:16'),
(4401, 6, 4383, 'feedback.create', '{\"feedback_number\":\"MSK-2026-0002\"}', '10.7.110.100', '2026-08-03 07:54:04'),
(4402, 5, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 07:54:16'),
(4403, 3, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 07:54:24'),
(4404, 6, 2183, 'feedback.create', '{\"feedback_number\":\"MSK-2026-0003\"}', '10.7.110.100', '2026-08-03 07:56:06'),
(4405, 3, 4383, 'feedback.respond', '{\"feedback_number\":\"MSK-2026-0002\"}', '10.7.110.100', '2026-08-03 07:56:50'),
(4406, 3, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 08:18:33'),
(4407, 5, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 08:18:40'),
(4408, 5, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 08:19:09'),
(4409, 2, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 08:19:16'),
(4410, 2, 4728, 'document.approve', '{\"status\":\"published\",\"doc_number_final\":\"PPA-ADRO-SOP-ICTMD-01\"}', '10.7.110.100', '2026-08-03 08:19:26'),
(4411, 2, 2183, 'document.cancel_revision_b', NULL, '10.7.110.100', '2026-08-03 08:19:34'),
(4412, 2, NULL, 'user.logout', NULL, '10.7.110.100', '2026-08-03 08:19:41'),
(4413, 3, NULL, 'user.login', NULL, '10.7.110.100', '2026-08-03 08:19:50'),
(4414, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-03 10:27:37'),
(4415, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-03 10:27:43'),
(4416, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-03 10:27:48'),
(4954, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-03 14:34:32'),
(4955, 3, NULL, 'off.create', '{\"jenis\":\"cuti\",\"mulai\":\"2026-08-03\",\"sampai\":\"2026-08-06\"}', '127.0.0.1', '2026-08-03 14:34:34'),
(4956, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-03 14:34:52'),
(5315, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-03 14:59:33'),
(5316, 3, NULL, 'off.create', '{\"jenis\":\"cuti\",\"mulai\":\"2026-08-03\",\"sampai\":\"2026-08-04\"}', '127.0.0.1', '2026-08-03 15:06:43'),
(5317, 3, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-03 15:07:21'),
(5318, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-03 15:07:28'),
(5319, 5, 7260, 'document.create', '{\"doc_number\":\"PPA-ADRO-SOP-ICTMD-08\",\"type\":\"SOP\",\"department\":\"ICTMD\"}', '127.0.0.1', '2026-08-03 15:07:37'),
(6366, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-03 15:43:11'),
(6367, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-03 15:43:18'),
(6853, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-03 23:46:25'),
(6854, 3, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 00:40:20'),
(6855, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 00:40:25'),
(6856, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 00:40:35'),
(6857, 2, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 00:40:40'),
(6858, 2, NULL, 'off.create', '{\"jenis\":\"off_day\",\"mulai\":\"2026-08-04\",\"sampai\":\"2026-08-07\"}', '127.0.0.1', '2026-08-04 00:41:20'),
(6859, 2, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 00:41:27'),
(6860, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 00:41:30'),
(6861, 5, 8216, 'document.create', '{\"doc_number\":\"PPA-ADRO-SOP-ICTMD-09\",\"type\":\"SOP\",\"department\":\"ICTMD\"}', '127.0.0.1', '2026-08-04 00:41:35'),
(6862, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 00:44:01'),
(6863, 6, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 00:44:06'),
(6864, 6, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 00:44:24'),
(6865, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 00:51:57'),
(6866, 3, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 00:53:34'),
(6867, 1294, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 00:53:38'),
(6868, 1294, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 00:54:08'),
(6869, 2, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 00:54:13'),
(7384, 2, 8536, 'document.request_revision', '{\"from_document_id\":3233,\"no_revisi\":4}', '127.0.0.1', '2026-08-04 01:12:28'),
(7385, 2, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:12:35'),
(7386, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:12:41'),
(7387, 5, 8536, 'document.submit', '{\"status\":\"waiting_for_review\",\"round\":0}', '127.0.0.1', '2026-08-04 01:14:05'),
(7388, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:14:08'),
(7389, 679, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:14:15'),
(7390, 679, 8536, 'document.review_start', NULL, '127.0.0.1', '2026-08-04 01:14:21'),
(7391, 679, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:17:07'),
(7392, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:17:11'),
(7709, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:32:54'),
(7710, 679, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:32:58'),
(7711, 679, 8536, 'document.review_approve', NULL, '127.0.0.1', '2026-08-04 01:33:49'),
(7712, 679, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:33:53'),
(7713, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:34:05'),
(7714, 3, 8536, 'document.approve', '{\"status\":\"published\",\"doc_number_final\":\"PPA-ADRO-JSA-ICTMD-06\"}', '127.0.0.1', '2026-08-04 01:34:29'),
(7715, 3, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:36:51'),
(7716, 1, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:36:57'),
(7717, 1, NULL, 'user.md_ai_toggle', '{\"user\":\"MD-0001\",\"ai_aktif\":false}', '127.0.0.1', '2026-08-04 01:37:05'),
(7718, 1, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:37:09'),
(7719, 1294, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:37:13'),
(7970, 1294, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:47:09'),
(7971, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:47:13'),
(7972, 3, 8910, 'document.request_revision', '{\"from_document_id\":8536,\"no_revisi\":0}', '127.0.0.1', '2026-08-04 01:49:24'),
(7973, 3, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:49:27'),
(7974, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:49:31'),
(8486, 5, 8910, 'document.submit', '{\"status\":\"waiting_for_review\",\"round\":0}', '127.0.0.1', '2026-08-04 01:59:08'),
(8487, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 01:59:11'),
(8488, 679, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 01:59:15'),
(8489, 679, 8910, 'document.review_start', NULL, '127.0.0.1', '2026-08-04 01:59:21'),
(8490, 679, 8910, 'document.review_approve', NULL, '127.0.0.1', '2026-08-04 02:00:08'),
(8491, 679, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 02:00:39'),
(8492, 5, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 02:00:44'),
(8493, 5, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 02:00:55'),
(8494, 3, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 02:00:59'),
(8495, 3, 8910, 'document.approve', '{\"status\":\"published\",\"doc_number_final\":\"PPA-ADRO-JSA-ICTMD-06\"}', '127.0.0.1', '2026-08-04 02:01:08'),
(8496, 3, NULL, 'user.logout', NULL, '127.0.0.1', '2026-08-04 02:01:28'),
(8497, 1294, NULL, 'user.login', NULL, '127.0.0.1', '2026-08-04 02:01:31');

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('smartpro-cache-1281013bb37c29c8e1b7a1a7fcbd057d93af1bce', 'i:1;', 1785743689),
('smartpro-cache-1281013bb37c29c8e1b7a1a7fcbd057d93af1bce:timer', 'i:1785743689;', 1785743689),
('smartpro-cache-5c785c036466adea360111aa28563bfd556b5fba', 'i:1;', 1785739179),
('smartpro-cache-5c785c036466adea360111aa28563bfd556b5fba:timer', 'i:1785739179;', 1785739179),
('smartpro-cache-5da31686a2a1ac0d4e3283564b2dccb24dfa3374', 'i:1;', 1785547114),
('smartpro-cache-5da31686a2a1ac0d4e3283564b2dccb24dfa3374:timer', 'i:1785547114;', 1785547114),
('smartpro-cache-9856d5bb9efa20c9df820ee47afaf7bbc2f393ff', 'i:1;', 1785560493),
('smartpro-cache-9856d5bb9efa20c9df820ee47afaf7bbc2f393ff:timer', 'i:1785560493;', 1785560493),
('smartpro-cache-libur_nasional:2026', 'a:0:{}', 1785854073),
('smartpro-cache-sh0001|10.7.110.100', 'i:1;', 1785720989),
('smartpro-cache-sh0001|10.7.110.100:timer', 'i:1785720989;', 1785720989),
('smartpro-cache-she-0001|127.0.0.1', 'i:1;', 1785807297),
('smartpro-cache-she-0001|127.0.0.1:timer', 'i:1785807297;', 1785807297),
('smartpro-cache-spatie.permission.cache', 'a:3:{s:5:\"alias\";a:4:{s:1:\"a\";s:2:\"id\";s:1:\"b\";s:4:\"name\";s:1:\"c\";s:10:\"guard_name\";s:1:\"r\";s:5:\"roles\";}s:11:\"permissions\";a:18:{i:0;a:4:{s:1:\"a\";i:1;s:1:\"b\";s:15:\"document.create\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:2:{i:0;i:1;i:1;i:4;}}i:1;a:4:{s:1:\"a\";i:2;s:1:\"b\";s:13:\"document.edit\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:2:{i:0;i:1;i:1;i:4;}}i:2;a:4:{s:1:\"a\";i:3;s:1:\"b\";s:15:\"document.submit\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:2:{i:0;i:1;i:1;i:4;}}i:3;a:4:{s:1:\"a\";i:4;s:1:\"b\";s:15:\"document.delete\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:2:{i:0;i:1;i:1;i:4;}}i:4;a:4:{s:1:\"a\";i:5;s:1:\"b\";s:15:\"document.review\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:3:{i:0;i:1;i:1;i:3;i:2;i:7;}}i:5;a:4:{s:1:\"a\";i:6;s:1:\"b\";s:16:\"document.approve\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:4:{i:0;i:1;i:1;i:2;i:2;i:3;i:3;i:7;}}i:6;a:4:{s:1:\"a\";i:7;s:1:\"b\";s:16:\"document.publish\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:2:{i:0;i:1;i:1;i:2;}}i:7;a:4:{s:1:\"a\";i:8;s:1:\"b\";s:24:\"document.view_department\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:5:{i:0;i:1;i:1;i:3;i:2;i:4;i:3;i:6;i:4;i:7;}}i:8;a:4:{s:1:\"a\";i:9;s:1:\"b\";s:19:\"document.view_scope\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:1:{i:0;i:1;}}i:9;a:4:{s:1:\"a\";i:10;s:1:\"b\";s:17:\"document.view_all\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:3:{i:0;i:1;i:1;i:2;i:2;i:8;}}i:10;a:4:{s:1:\"a\";i:11;s:1:\"b\";s:11:\"user.manage\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:1:{i:0;i:1;}}i:11;a:4:{s:1:\"a\";i:12;s:1:\"b\";s:25:\"user.approve_registration\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:5:{i:0;i:1;i:1;i:2;i:2;i:3;i:3;i:4;i:4;i:7;}}i:12;a:4:{s:1:\"a\";i:13;s:1:\"b\";s:17:\"user.create_staff\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:1:{i:0;i:1;}}i:13;a:4:{s:1:\"a\";i:14;s:1:\"b\";s:22:\"document.change_status\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:1:{i:0;i:1;}}i:14;a:4:{s:1:\"a\";i:15;s:1:\"b\";s:10:\"audit.view\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:6:{i:0;i:1;i:1;i:2;i:2;i:3;i:3;i:4;i:4;i:7;i:5;i:8;}}i:15;a:4:{s:1:\"a\";i:16;s:1:\"b\";s:25:\"document.request_revision\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:4:{i:0;i:1;i:1;i:2;i:2;i:3;i:3;i:7;}}i:16;a:4:{s:1:\"a\";i:17;s:1:\"b\";s:19:\"document.review_jsa\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:2:{i:0;i:1;i:1;i:4;}}i:17;a:4:{s:1:\"a\";i:18;s:1:\"b\";s:18:\"document.review_md\";s:1:\"c\";s:3:\"web\";s:1:\"r\";a:2:{i:0;i:1;i:1;i:8;}}}s:5:\"roles\";a:7:{i:0;a:3:{s:1:\"a\";i:1;s:1:\"b\";s:8:\"admin_it\";s:1:\"c\";s:3:\"web\";}i:1;a:3:{s:1:\"a\";i:4;s:1:\"b\";s:12:\"group_leader\";s:1:\"c\";s:3:\"web\";}i:2;a:3:{s:1:\"a\";i:3;s:1:\"b\";s:12:\"section_head\";s:1:\"c\";s:3:\"web\";}i:3;a:3:{s:1:\"a\";i:7;s:1:\"b\";s:15:\"departemen_head\";s:1:\"c\";s:3:\"web\";}i:4;a:3:{s:1:\"a\";i:2;s:1:\"b\";s:8:\"pimpinan\";s:1:\"c\";s:3:\"web\";}i:5;a:3:{s:1:\"a\";i:6;s:1:\"b\";s:5:\"staff\";s:1:\"c\";s:3:\"web\";}i:6;a:3:{s:1:\"a\";i:8;s:1:\"b\";s:22:\"management_development\";s:1:\"c\";s:3:\"web\";}}}', 1785890411);

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `departments`
--

CREATE TABLE `departments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `code` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `alias` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `departments`
--

INSERT INTO `departments` (`id`, `code`, `name`, `alias`, `created_at`, `updated_at`) VALUES
(1, 'SHE', 'Safety, Health & Environment', NULL, '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(2, 'PLANT', 'Plant', NULL, '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(3, 'HCGA', 'Human Capital & General Affairs', NULL, '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(4, 'FAW-SCM', 'Finance, Accounting & Warehouse — Supply Chain Management', 'FALOG', '2026-07-12 00:37:14', '2026-07-31 04:18:21'),
(5, 'ICTMD', 'ICT & Management Development', NULL, '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(6, 'PRODUKSI', 'Produksi', NULL, '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(7, 'ENGINEERING', 'Engineering', NULL, '2026-07-12 00:37:14', '2026-07-12 00:37:14');

-- --------------------------------------------------------

--
-- Table structure for table `documents`
--

CREATE TABLE `documents` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `doc_number_temp` varchar(255) DEFAULT NULL,
  `doc_number_final` varchar(255) DEFAULT NULL,
  `doc_number` varchar(255) DEFAULT NULL,
  `doc_number_manual` tinyint(1) NOT NULL DEFAULT 0,
  `document_type_id` bigint(20) UNSIGNED NOT NULL,
  `department_id` bigint(20) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `status` enum('verifikasi_md','draft','waiting_for_review','in_review','rejected','pending_approval','published','sedang_direvisi','obsolete','submitted','needs_revision','archived') NOT NULL DEFAULT 'draft',
  `current_step` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `revision_round` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `no_revisi` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `revises_document_id` bigint(20) UNSIGNED DEFAULT NULL,
  `edisi` varchar(255) DEFAULT NULL,
  `is_controlled` tinyint(1) NOT NULL DEFAULT 1,
  `reviewer_id` bigint(20) UNSIGNED DEFAULT NULL,
  `approver_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_by` bigint(20) UNSIGNED NOT NULL,
  `submitted_at` timestamp NULL DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `documents`
--

INSERT INTO `documents` (`id`, `doc_number_temp`, `doc_number_final`, `doc_number`, `doc_number_manual`, `document_type_id`, `department_id`, `title`, `status`, `current_step`, `revision_round`, `no_revisi`, `revises_document_id`, `edisi`, `is_controlled`, `reviewer_id`, `approver_id`, `created_by`, `submitted_at`, `published_at`, `created_at`, `updated_at`, `deleted_at`) VALUES
(2037, 'PPA-ADRO-JSA-ICTMD-06', 'PPA-ADRO-JSA-ICTMD-02', 'PPA-ADRO-JSA-ICTMD-06', 0, 4, 5, 'JSA TESTING NEW SESSION', 'obsolete', 2, 0, 0, NULL, NULL, 1, 3, 2, 5, '2026-07-21 13:21:24', '2026-07-21 13:30:34', '2026-07-21 13:11:09', '2026-07-21 13:51:31', NULL),
(2038, NULL, 'PPA-ADRO-JSA-ICTMD-06', 'PPA-ADRO-JSA-ICTMD-06', 0, 4, 5, 'JSA TESTING NEW SESSION', 'obsolete', 3, 1, 1, 2037, '1', 1, 3, 2, 5, '2026-07-21 13:48:03', '2026-07-21 13:51:31', '2026-07-21 13:35:15', '2026-07-23 02:29:38', NULL),
(2039, 'PPA-ADRO-SOP-ICTMD-05', 'PPA-ADRO-SOP-ICTMD-04', 'PPA-ADRO-SOP-ICTMD-05', 0, 1, 5, 'SOP HANDOVER', 'obsolete', 2, 0, 0, NULL, NULL, 1, 3, 2, 5, '2026-07-21 14:39:20', '2026-07-21 14:43:20', '2026-07-21 14:30:05', '2026-07-25 01:08:16', NULL),
(2182, NULL, 'PPA-ADRO-JSA-ICTMD-06', 'PPA-ADRO-JSA-ICTMD-06', 0, 4, 5, 'JSA TESTING NEW SESSION', 'obsolete', 3, 0, 2, 2038, '1', 1, 3, 2, 5, '2026-07-23 00:12:28', '2026-07-24 08:30:30', '2026-07-23 00:02:12', '2026-07-25 04:15:23', NULL),
(2183, NULL, 'PPA-ADRO-SOP-ICTMD-05', 'PPA-ADRO-SOP-ICTMD-05', 0, 1, 5, 'SOP HANDOVER', 'published', 3, 0, 1, 2039, '1', 1, 3, 2, 5, '2026-07-23 00:08:17', '2026-07-25 01:08:16', '2026-07-23 00:02:15', '2026-08-03 08:19:34', NULL),
(3228, 'PPA-ADRO-SP-ICTMD-03', 'PPA-ADRO-SP-ICTMD-01', 'PPA-ADRO-SP-ICTMD-03', 0, 3, 5, 'Testing SP', 'published', 2, 0, 0, NULL, NULL, 1, 3, 3, 5, '2026-07-25 00:58:07', '2026-07-25 01:02:29', '2026-07-25 00:42:20', '2026-07-25 01:02:29', NULL),
(3229, 'PPA-ADRO-IK-ICTMD-08', 'PPA-ADRO-IK-ICTMD-01', 'PPA-ADRO-IK-ICTMD-08', 0, 2, 5, 'Testing Instruksi Kerja', 'published', 1, 0, 0, NULL, NULL, 1, 3, 3, 5, '2026-07-25 01:14:31', '2026-07-25 01:17:04', '2026-07-25 01:09:13', '2026-07-25 01:17:04', NULL),
(3232, 'PPA-ADRO-SOP-SHE-02', 'PPA-ADRO-SOP-SHE-01', 'PPA-ADRO-SOP-SHE-02', 0, 1, 1, 'Pelaporan Insiden & Near Miss', 'published', 2, 0, 0, NULL, NULL, 1, 22, 2, 679, '2026-07-25 02:35:57', '2026-07-31 04:09:05', '2026-07-25 02:30:25', '2026-07-31 04:09:05', NULL),
(3233, NULL, 'PPA-ADRO-JSA-ICTMD-06', 'PPA-ADRO-JSA-ICTMD-06', 0, 4, 5, 'JSA TESTING NEW SESSION', 'obsolete', 3, 0, 3, 2182, '1', 1, 22, 22, 5, '2026-07-25 03:21:55', '2026-07-25 04:15:23', '2026-07-25 03:19:39', '2026-08-04 01:34:29', NULL),
(3952, 'PPA-ADRO-SOP-ICTMD-10', 'PPA-ADRO-SOP-ICTMD-02', 'PPA-ADRO-SOP-ICTMD-10', 0, 1, 5, 'Testing Dokumen SOP', 'obsolete', 2, 0, 0, NULL, NULL, 1, 3, 2, 5, '2026-08-01 02:52:37', '2026-08-01 02:53:25', '2026-07-28 00:30:15', '2026-08-01 06:15:07', NULL),
(4383, 'PPA-ADRO-SOP-ICTMD-01', 'PPA-ADRO-SOP-ICTMD-01', 'PPA-ADRO-SOP-ICTMD-01', 0, 1, 5, 'Penggunaan Radio', 'obsolete', 2, 0, 0, NULL, NULL, 1, 3, 2, 5, '2026-07-31 04:02:30', '2026-08-01 02:41:49', '2026-07-31 03:47:34', '2026-08-03 08:19:26', NULL),
(4728, NULL, 'PPA-ADRO-SOP-ICTMD-01', 'PPA-ADRO-SOP-ICTMD-01', 0, 1, 5, 'Penggunaan Radio', 'published', 3, 0, 1, 4383, '1', 1, 3, 2, 5, '2026-08-01 02:48:03', '2026-08-03 08:19:26', '2026-08-01 02:44:22', '2026-08-03 08:19:26', NULL),
(4815, NULL, 'PPA-ADRO-SOP-ICTMD-10', 'PPA-ADRO-SOP-ICTMD-10', 0, 1, 5, 'Testing Dokumen SOP', 'published', 3, 1, 1, 3952, '1', 1, 3, 2, 5, '2026-08-01 06:14:10', '2026-08-01 06:15:06', '2026-08-01 06:09:24', '2026-08-01 06:15:06', NULL),
(5246, 'PPA-ADRO-SOP-ICTMD-03', NULL, 'PPA-ADRO-SOP-ICTMD-03', 0, 1, 5, 'TEST MD', 'draft', 1, 0, 0, NULL, NULL, 1, NULL, NULL, 5, NULL, NULL, '2026-08-03 01:11:35', '2026-08-03 01:17:43', '2026-08-03 01:17:43'),
(5247, 'PPA-ADRO-SOP-ICTMD-06', 'PPA-ADRO-SOP-ICTMD-03', 'PPA-ADRO-SOP-ICTMD-06', 0, 1, 5, 'TEST MD', 'published', 2, 0, 0, NULL, NULL, 1, 3, 2, 5, '2026-08-03 01:12:31', '2026-08-03 03:17:02', '2026-08-03 01:11:35', '2026-08-03 03:17:02', NULL),
(5506, 'PPA-ADRO-JSA-ICTMD-01', NULL, 'PPA-ADRO-JSA-ICTMD-01', 0, 4, 5, 'emiodwfks', 'draft', 1, 0, 0, NULL, NULL, 1, NULL, NULL, 5, NULL, NULL, '2026-08-03 02:24:17', '2026-08-03 02:24:17', NULL),
(5941, 'PPA-ADRO-SOP-ICTMD-07', NULL, 'PPA-ADRO-SOP-ICTMD-07', 0, 1, 5, 'acikodms', 'verifikasi_md', 2, 0, 0, NULL, NULL, 1, 3, 2, 5, '2026-08-03 03:14:25', NULL, '2026-08-03 03:13:53', '2026-08-03 03:14:47', NULL),
(7260, 'PPA-ADRO-SOP-ICTMD-08', NULL, 'PPA-ADRO-SOP-ICTMD-08', 0, 1, 5, 'L;,', 'draft', 2, 0, 0, NULL, NULL, 1, NULL, NULL, 5, NULL, NULL, '2026-08-03 15:07:37', '2026-08-03 15:07:46', NULL),
(8216, 'PPA-ADRO-SOP-ICTMD-09', NULL, 'PPA-ADRO-SOP-ICTMD-09', 0, 1, 5, 'CDA', 'draft', 1, 0, 0, NULL, NULL, 1, 3, 2, 5, NULL, NULL, '2026-08-04 00:41:35', '2026-08-04 00:42:46', NULL),
(8536, NULL, 'PPA-ADRO-JSA-ICTMD-06', 'PPA-ADRO-JSA-ICTMD-06', 0, 4, 5, 'JSA TESTING NEW SESSION', 'obsolete', 2, 0, 4, 3233, '1', 1, 679, 3, 5, '2026-08-04 01:14:05', '2026-08-04 01:34:29', '2026-08-04 01:12:28', '2026-08-04 02:01:08', NULL),
(8910, NULL, 'PPA-ADRO-JSA-ICTMD-06', 'PPA-ADRO-JSA-ICTMD-06', 0, 4, 5, 'JSA TESTING NEW SESSION', 'published', 2, 0, 0, 8536, '2', 1, 679, 3, 5, '2026-08-04 01:59:08', '2026-08-04 02:01:08', '2026-08-04 01:49:24', '2026-08-04 02:01:08', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `document_authors`
--

CREATE TABLE `document_authors` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `document_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `document_authors`
--

INSERT INTO `document_authors` (`id`, `document_id`, `user_id`, `is_primary`, `created_at`, `updated_at`) VALUES
(2037, 2037, 5, 1, '2026-07-21 13:11:09', '2026-07-21 13:11:09'),
(2038, 2038, 5, 1, '2026-07-21 13:35:15', '2026-07-21 13:35:15'),
(2039, 2039, 5, 1, '2026-07-21 14:30:05', '2026-07-21 14:30:05'),
(2040, 2039, 6, 0, '2026-07-21 14:39:20', '2026-07-21 14:39:20'),
(2183, 2182, 5, 1, '2026-07-23 00:02:12', '2026-07-23 00:02:12'),
(2184, 2183, 5, 1, '2026-07-23 00:02:15', '2026-07-23 00:02:15'),
(3231, 3228, 5, 1, '2026-07-25 00:42:20', '2026-07-25 00:42:20'),
(3232, 3228, 474, 0, '2026-07-25 00:58:07', '2026-07-25 00:58:07'),
(3233, 3229, 5, 1, '2026-07-25 01:09:13', '2026-07-25 01:09:13'),
(3234, 3229, 474, 0, '2026-07-25 01:14:31', '2026-07-25 01:14:31'),
(3237, 3232, 679, 1, '2026-07-25 02:30:25', '2026-07-25 02:30:25'),
(3238, 3232, 5, 0, '2026-07-25 02:35:57', '2026-07-25 02:35:57'),
(3239, 3233, 5, 1, '2026-07-25 03:19:39', '2026-07-25 03:19:39'),
(3960, 3952, 5, 1, '2026-07-28 00:30:15', '2026-07-28 00:30:15'),
(4402, 4383, 5, 1, '2026-07-31 03:47:34', '2026-07-31 03:47:34'),
(4403, 4383, 474, 0, '2026-07-31 04:02:30', '2026-07-31 04:02:30'),
(4756, 4728, 5, 1, '2026-08-01 02:44:22', '2026-08-01 02:44:22'),
(4757, 4728, 474, 0, '2026-08-01 02:47:25', '2026-08-01 02:47:25'),
(4758, 3952, 474, 0, '2026-08-01 02:52:37', '2026-08-01 02:52:37'),
(4847, 4815, 5, 1, '2026-08-01 06:09:24', '2026-08-01 06:09:24'),
(4848, 4815, 474, 0, '2026-08-01 06:10:15', '2026-08-01 06:10:15'),
(5289, 5246, 5, 1, '2026-08-03 01:11:35', '2026-08-03 01:11:35'),
(5290, 5247, 5, 1, '2026-08-03 01:11:35', '2026-08-03 01:11:35'),
(5291, 5247, 474, 0, '2026-08-03 01:12:31', '2026-08-03 01:12:31'),
(5556, 5506, 5, 1, '2026-08-03 02:24:17', '2026-08-03 02:24:17'),
(6001, 5941, 5, 1, '2026-08-03 03:13:53', '2026-08-03 03:13:53'),
(6002, 5941, 474, 0, '2026-08-03 03:14:25', '2026-08-03 03:14:25'),
(7333, 7260, 5, 1, '2026-08-03 15:07:37', '2026-08-03 15:07:37'),
(8325, 8216, 5, 1, '2026-08-04 00:41:35', '2026-08-04 00:41:35'),
(8657, 8536, 5, 1, '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(9050, 8910, 5, 1, '2026-08-04 01:49:24', '2026-08-04 01:49:24');

-- --------------------------------------------------------

--
-- Table structure for table `document_contents`
--

CREATE TABLE `document_contents` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `document_id` bigint(20) UNSIGNED NOT NULL,
  `section_key` varchar(255) NOT NULL,
  `value_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`value_json`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `document_contents`
--

INSERT INTO `document_contents` (`id`, `document_id`, `section_key`, `value_json`, `created_at`, `updated_at`) VALUES
(1649, 2037, 'lokasi_kerja', NULL, '2026-07-21 13:11:33', '2026-07-21 13:11:33'),
(1650, 2037, 'apd', '[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"]', '2026-07-21 13:11:33', '2026-07-21 13:12:15'),
(1651, 2037, 'tools', '[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]', '2026-07-21 13:11:33', '2026-07-21 13:13:27'),
(1652, 2037, 'form_tgl_efektif', '\"2026-07-22\"', '2026-07-21 13:11:33', '2026-07-21 13:13:16'),
(1653, 2037, 'analisa', '[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan.\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}]', '2026-07-21 13:14:09', '2026-07-21 13:21:00'),
(1654, 2038, 'analisa', '[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan.\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}]', '2026-07-21 13:35:15', '2026-07-21 13:35:15'),
(1655, 2038, 'apd', '[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"]', '2026-07-21 13:35:15', '2026-07-21 13:35:15'),
(1656, 2038, 'form_tgl_efektif', '\"2026-07-22\"', '2026-07-21 13:35:15', '2026-07-21 13:35:15'),
(1657, 2038, 'lokasi_kerja', '\"View Point\"', '2026-07-21 13:35:15', '2026-07-21 13:40:48'),
(1658, 2038, 'tools', '[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]', '2026-07-21 13:35:15', '2026-07-21 13:35:15'),
(1659, 2038, 'catatan_revisi', '[{\"no_rev\":1,\"tanggal\":\"2026-07-21\",\"halaman\":\"1\",\"catatan\":\"Penambahan Lokasi Kerja\"}]', '2026-07-21 13:41:18', '2026-07-21 13:41:29'),
(1660, 2039, 'tujuan', '[\"Menetapkan tata cara pelaksanaan proses handover perangkat, pekerjaan, maupun dokumen agar berjalan tertib, terdokumentasi, dan dapat dipertanggungjawabkan.\",\"Memastikan seluruh aset, informasi, dan tanggung jawab telah diserahkan secara lengkap kepada pihak penerima.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\",\"Menjamin adanya bukti administrasi atas setiap proses handover yang dilakukan.\"]', '2026-07-21 14:31:09', '2026-07-21 14:31:23'),
(1661, 2039, 'ruang_lingkup', '[\"SOP ini berlaku untuk seluruh proses handover perangkat IT, dokumen, akun sistem, dan pekerjaan yang dikelola oleh Departemen ICT.\",\"SOP ini diterapkan pada kegiatan serah terima antar personel, antar shift, maupun pada saat mutasi, cuti panjang, resign, atau pergantian PIC.\",\"SOP ini mencakup proses persiapan, pemeriksaan, verifikasi, dokumentasi, hingga persetujuan handover.\",\"SOP ini berlaku bagi seluruh karyawan, kontraktor, maupun pihak ketiga yang terlibat dalam proses handover.\"]', '2026-07-21 14:31:09', '2026-07-21 14:31:56'),
(1662, 2039, 'referensi', '[\"Kebijakan Pengelolaan Aset Teknologi Informasi PT PPA\",\"Standar Operasional Departemen ICT mengenai Manajemen Aset IT.\",\"Peraturan Perusahaan terkait Pengelolaan Dokumen dan Serah Terima Aset.\",\"ISO 9001:2015 \\u2013 Quality Management System.\",\"ISO\\/IEC 27001 \\u2013 Information Security Management System.\"]', '2026-07-21 14:31:09', '2026-07-21 14:32:30'),
(1663, 2039, 'definisi', '[\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Pemberi Handover adalah personel yang menyerahkan aset, dokumen, pekerjaan, atau tanggung jawab kepada pihak lain.\",\"Penerima Handover adalah personel yang menerima aset, dokumen, pekerjaan, atau tanggung jawab serta bertanggung jawab atas pengelolaannya setelah proses serah terima selesai.\",\"Checklist Handover adalah daftar pemeriksaan yang digunakan untuk memastikan seluruh item yang diserahterimakan telah lengkap dan sesuai.\",\"Berita Acara Serah Terima (BAST) adalah dokumen resmi yang menjadi bukti telah dilaksanakannya proses handover antara kedua belah pihak.\"]', '2026-07-21 14:31:09', '2026-07-21 14:32:59'),
(1664, 2039, 'aktivitas', '[{\"sub_judul\":\"Persiapan Handover\",\"deskripsi\":\"Pemberi handover menyiapkan seluruh aset, dokumen, akun, serta informasi pekerjaan yang akan diserahterimakan dan memastikan seluruh data telah lengkap.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pemeriksaan Kelengkapan\",\"deskripsi\":\"Melakukan pemeriksaan terhadap aset, dokumen, akun, lisensi, maupun pekerjaan yang akan diserahterimakan berdasarkan checklist handover.\",\"pic\":\"Pemberi Handover \\/ Penerima Handover\"},{\"sub_judul\":\"Pelaksanaan Handover\",\"deskripsi\":\"Melaksanakan proses serah terima aset, pekerjaan, dan informasi kepada penerima serta memberikan penjelasan mengenai kondisi dan status pekerjaan.\",\"pic\":\"Pemberi Handover\"},{\"sub_judul\":\"Verifikasi Hasil Handover\",\"deskripsi\":\"Penerima melakukan verifikasi terhadap seluruh aset, dokumen, maupun pekerjaan yang diterima untuk memastikan kesesuaian dengan checklist handover.\",\"pic\":\"Penerima Handover\"},{\"sub_judul\":\"Dokumentasi dan Persetujuan\",\"deskripsi\":\"Mengisi Berita Acara Serah Terima (BAST), memperoleh tanda tangan pihak terkait, serta mengarsipkan dokumen handover sebagai bukti administrasi.\",\"pic\":\"Admin ICT \\/ Document Control\"},{\"sub_judul\":\"Penutupan Proses Handover\",\"deskripsi\":\"Melakukan pembaruan data inventaris, penyesuaian hak akses apabila diperlukan, serta menyatakan proses handover telah selesai.\",\"pic\":\"ICT Administrator\"}]', '2026-07-21 14:33:55', '2026-07-21 14:38:06'),
(1665, 2039, 'lampiran', '[{\"judul\":\"Form Checklist Handover\",\"keterangan\":\"Daftar pemeriksaan yang digunakan untuk memastikan seluruh aset, dokumen, akun, dan pekerjaan telah diserahterimakan secara lengkap.\",\"gambar\":null},{\"judul\":\"Berita Acara Serah Terima (BAST)\",\"keterangan\":\"Dokumen resmi yang berisi informasi proses handover serta ditandatangani oleh pemberi, penerima, dan pihak yang berwenang sebagai bukti serah terima.\",\"gambar\":null},{\"judul\":\"Daftar Inventaris Aset\",\"keterangan\":\"Daftar aset yang diserahterimakan, meliputi nama aset, nomor inventaris, kondisi aset, dan keterangan lainnya.\",\"gambar\":null},{\"judul\":\"Dokumentasi Foto Handover\",\"keterangan\":\"Dokumentasi berupa foto yang menunjukkan proses serah terima aset atau pekerjaan sebagai bukti pelaksanaan handover.\",\"gambar\":null}]', '2026-07-21 14:33:55', '2026-07-21 14:38:48'),
(1818, 2182, 'analisa', '[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan dan pastikan mengganti peralatan yang rusak atau tidak layak pakai, sehingga akan di gunakan peralatan yang sesuai fungsi dan spesifikasinya\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}]', '2026-07-23 00:02:12', '2026-07-23 00:09:17'),
(1819, 2182, 'apd', '[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"]', '2026-07-23 00:02:12', '2026-07-23 00:02:12'),
(1820, 2182, 'catatan_revisi', '[{\"no_rev\":1,\"tanggal\":\"2026-07-21\",\"halaman\":\"1\",\"catatan\":\"Penambahan Lokasi Kerja\"},{\"no_rev\":2,\"tanggal\":\"2026-07-23\",\"halaman\":\"2\",\"catatan\":\"Perubahan standar prosedur kerja\"}]', '2026-07-23 00:02:12', '2026-07-23 00:12:08'),
(1821, 2182, 'form_tgl_efektif', '\"2026-07-22\"', '2026-07-23 00:02:12', '2026-07-23 00:02:12'),
(1822, 2182, 'lokasi_kerja', '\"View Point\"', '2026-07-23 00:02:12', '2026-07-23 00:02:12'),
(1823, 2182, 'tools', '[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]', '2026-07-23 00:02:12', '2026-07-23 00:02:12'),
(1824, 2183, 'aktivitas', '[{\"sub_judul\":\"Persiapan Handover\",\"deskripsi\":\"Pemberi handover menyiapkan seluruh aset, dokumen, akun, serta informasi pekerjaan yang akan diserahterimakan dan memastikan seluruh data telah lengkap.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pemeriksaan Kelengkapan\",\"deskripsi\":\"Melakukan pemeriksaan terhadap aset, dokumen, akun, lisensi, maupun pekerjaan yang akan diserahterimakan berdasarkan checklist handover.\",\"pic\":\"Pemberi Handover \\/ Penerima Handover\"},{\"sub_judul\":\"Pelaksanaan Handover\",\"deskripsi\":\"Melaksanakan proses serah terima aset, pekerjaan, dan informasi kepada penerima serta memberikan penjelasan mengenai kondisi dan status pekerjaan.\",\"pic\":\"Pemberi Handover\"},{\"sub_judul\":\"Verifikasi Hasil Handover\",\"deskripsi\":\"Penerima melakukan verifikasi terhadap seluruh aset, dokumen, maupun pekerjaan yang diterima untuk memastikan kesesuaian dengan checklist handover.\",\"pic\":\"Penerima Handover\"},{\"sub_judul\":\"Dokumentasi dan Persetujuan\",\"deskripsi\":\"Mengisi Berita Acara Serah Terima (BAST), memperoleh tanda tangan pihak terkait, serta mengarsipkan dokumen handover sebagai bukti administrasi.\",\"pic\":\"Admin ICT \\/ Document Control\"},{\"sub_judul\":\"Penutupan Proses Handover\",\"deskripsi\":\"Melakukan pembaruan data inventaris, penyesuaian hak akses apabila diperlukan, serta menyatakan proses handover telah selesai.\",\"pic\":\"ICT Administrator\"}]', '2026-07-23 00:02:15', '2026-07-23 00:02:15'),
(1825, 2183, 'definisi', '[\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Pemberi Handover adalah personel yang menyerahkan aset, dokumen, pekerjaan, atau tanggung jawab kepada pihak lain.\",\"Penerima Handover adalah personel yang menerima aset, dokumen, pekerjaan, atau tanggung jawab serta bertanggung jawab atas pengelolaannya setelah proses serah terima selesai.\",\"Checklist Handover adalah daftar pemeriksaan yang digunakan untuk memastikan seluruh item yang diserahterimakan telah lengkap dan sesuai.\",\"Berita Acara Serah Terima (BAST) adalah dokumen resmi yang menjadi bukti telah dilaksanakannya proses handover antara kedua belah pihak.\"]', '2026-07-23 00:02:15', '2026-07-23 00:02:15'),
(1826, 2183, 'lampiran', '[{\"judul\":\"Form Checklist Handover\",\"keterangan\":\"Daftar pemeriksaan yang digunakan untuk memastikan seluruh aset, dokumen, akun, dan pekerjaan telah diserahterimakan secara lengkap.\",\"gambar\":\"lampiran\\/ICTMD\\/SOP\\/img_6a615a5f085e0.png\"},{\"judul\":\"Berita Acara Serah Terima (BAST)\",\"keterangan\":\"Dokumen resmi yang berisi informasi proses handover serta ditandatangani oleh pemberi, penerima, dan pihak yang berwenang sebagai bukti serah terima.\",\"gambar\":null},{\"judul\":\"Daftar Inventaris Aset\",\"keterangan\":\"Daftar aset yang diserahterimakan, meliputi nama aset, nomor inventaris, kondisi aset, dan keterangan lainnya.\",\"gambar\":null},{\"judul\":\"Dokumentasi Foto Handover\",\"keterangan\":\"Dokumentasi berupa foto yang menunjukkan proses serah terima aset atau pekerjaan sebagai bukti pelaksanaan handover.\",\"gambar\":null}]', '2026-07-23 00:02:15', '2026-07-23 00:03:48'),
(1827, 2183, 'referensi', '[\"Kebijakan Pengelolaan Aset Teknologi Informasi PT PPA\",\"Standar Operasional Departemen ICT mengenai Manajemen Aset IT.\",\"Peraturan Perusahaan terkait Pengelolaan Dokumen dan Serah Terima Aset.\",\"ISO 9001:2015 \\u2013 Quality Management System.\",\"ISO\\/IEC 27001 \\u2013 Information Security Management System.\"]', '2026-07-23 00:02:15', '2026-07-23 00:02:15'),
(1828, 2183, 'ruang_lingkup', '[\"SOP ini berlaku untuk seluruh proses handover perangkat IT, dokumen, akun sistem, dan pekerjaan yang dikelola oleh Departemen ICT.\",\"SOP ini diterapkan pada kegiatan serah terima antar personel, antar shift, maupun pada saat mutasi, cuti panjang, resign, atau pergantian PIC.\",\"SOP ini mencakup proses persiapan, pemeriksaan, verifikasi, dokumentasi, hingga persetujuan handover.\",\"SOP ini berlaku bagi seluruh karyawan, kontraktor, maupun pihak ketiga yang terlibat dalam proses handover.\"]', '2026-07-23 00:02:15', '2026-07-23 00:02:15'),
(1829, 2183, 'tujuan', '[\"Menetapkan tata cara pelaksanaan proses handover perangkat, pekerjaan, maupun dokumen agar berjalan tertib, terdokumentasi, dan dapat dipertanggungjawabkan.\",\"Memastikan seluruh aset, informasi, dan tanggung jawab telah diserahkan secara lengkap kepada pihak penerima.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\",\"Menjamin adanya bukti administrasi atas setiap proses handover yang dilakukan.\"]', '2026-07-23 00:02:15', '2026-07-23 00:02:15'),
(1830, 2183, 'catatan_revisi', '[{\"no_rev\":1,\"tanggal\":\"2026-07-23\",\"halaman\":\"3\",\"catatan\":\"Penambahan foto pada lampiran\"}]', '2026-07-23 00:04:07', '2026-07-23 00:08:13'),
(2658, 2182, 'jsa_checklist', '{\"L0-B0-P0\":\"check\",\"L0-B0-P1\":\"check\",\"L0-B0-P2\":\"check\",\"L0-B1-P0\":\"check\",\"L0-B1-P1\":\"check\",\"L0-B1-P2\":\"check\",\"L0-B2-P0\":\"check\",\"L1-B0-P0\":\"check\",\"L1-B0-P1\":\"check\",\"L1-B0-P2\":\"check\",\"L1-B1-P0\":\"check\",\"L1-B1-P1\":\"check\",\"L1-B1-P2\":\"check\",\"L1-B2-P0\":\"check\",\"L2-B0-P0\":\"check\",\"L2-B0-P1\":\"check\",\"L2-B0-P2\":\"check\",\"L2-B1-P0\":\"check\",\"L2-B2-P0\":\"check\",\"L2-B2-P1\":\"check\",\"L2-B2-P2\":\"check\",\"L3-B0-P0\":\"check\",\"L3-B0-P1\":\"check\",\"L3-B0-P2\":\"check\",\"L3-B0-P3\":\"check\",\"L3-B1-P0\":\"check\",\"L3-B1-P1\":\"check\",\"L3-B1-P2\":\"check\",\"L3-B1-P3\":\"check\"}', '2026-07-24 08:30:05', '2026-07-24 08:30:05'),
(2659, 3228, 'tujuan', '[\"Menetapkan standar pelaksanaan proses produksi agar setiap tahapan dilakukan secara konsisten, terstruktur, dan sesuai dengan ketentuan yang berlaku.\",\"Menjamin bahwa seluruh produk yang dihasilkan memiliki kualitas yang seragam serta memenuhi spesifikasi yang telah ditetapkan perusahaan.\",\"Mengurangi potensi kesalahan produksi, pemborosan bahan baku, dan waktu proses melalui penerapan prosedur kerja yang baku.\",\"Meningkatkan efisiensi penggunaan sumber daya, baik tenaga kerja, mesin, maupun material selama proses produksi berlangsung.\",\"Menjadi pedoman bagi seluruh personel produksi dalam melaksanakan tugas, melakukan pengawasan, dan mengevaluasi hasil produksi secara berkesinambungan.\"]', '2026-07-25 00:43:36', '2026-07-25 00:50:24'),
(2660, 3228, 'ruang_lingkup', '[\"Standar produksi ini berlaku untuk seluruh kegiatan produksi mulai dari penerimaan bahan baku hingga produk selesai diproses.\",\"Meliputi proses persiapan bahan, pengoperasian mesin, proses produksi, pemeriksaan kualitas, pengemasan, dan penyimpanan produk.\",\"Berlaku bagi seluruh operator produksi, teknisi, petugas quality control, kepala produksi, serta pihak lain yang terlibat dalam proses produksi.\",\"Mengatur penggunaan mesin, peralatan, bahan baku, dokumen produksi, dan formulir pemeriksaan kualitas selama proses berlangsung.\",\"Tidak mencakup kegiatan distribusi, pemasaran, maupun layanan purna jual yang diatur dalam dokumen operasional lainnya.\"]', '2026-07-25 00:43:36', '2026-07-25 00:51:01'),
(2661, 3228, 'referensi', '[\"Kebijakan Manajemen Mutu Perusahaan.\",\"Standar Operasional Prosedur (SOP) Operasional.\",\"Pedoman Sistem Manajemen Dokumen.\",\"Peraturan Perusahaan yang berlaku.\"]', '2026-07-25 00:43:36', '2026-07-25 00:44:49'),
(2662, 3228, 'definisi', '[\"Standar Produksi adalah dokumen yang berisi ketentuan, persyaratan, metode kerja, serta parameter yang digunakan sebagai pedoman dalam melaksanakan seluruh kegiatan produksi. Dokumen ini bertujuan untuk memastikan setiap proses produksi dilakukan secara konsisten, efisien, aman, dan menghasilkan produk yang memiliki kualitas sesuai dengan spesifikasi yang telah ditetapkan oleh perusahaan.\",\"Proses produksi merupakan rangkaian aktivitas yang dimulai dari penerimaan bahan baku, persiapan material, pengolahan menggunakan mesin atau peralatan, pemeriksaan kualitas, hingga proses pengemasan produk jadi. Seluruh tahapan tersebut harus dilaksanakan sesuai standar yang telah ditetapkan untuk menjaga mutu produk, efisiensi proses, serta keselamatan kerja.\",\"Bahan baku adalah seluruh material utama maupun bahan pendukung yang digunakan dalam proses produksi untuk menghasilkan suatu produk. Setiap bahan baku harus memenuhi spesifikasi kualitas, jumlah, dan kondisi yang telah ditentukan serta melalui proses pemeriksaan sebelum digunakan dalam kegiatan produksi.\",\"Quality Control (QC) adalah kegiatan pemeriksaan, pengujian, dan verifikasi terhadap bahan baku, proses produksi, maupun produk akhir untuk memastikan seluruh hasil produksi memenuhi standar mutu perusahaan. Apabila ditemukan ketidaksesuaian, petugas QC berhak memberikan rekomendasi perbaikan atau menghentikan proses produksi sampai masalah tersebut diselesaikan.\",\"Produk jadi adalah hasil akhir dari seluruh rangkaian proses produksi yang telah memenuhi persyaratan kualitas, kuantitas, fungsi, dan spesifikasi teknis sesuai standar perusahaan. Produk yang dinyatakan layak akan didokumentasikan, dikemas sesuai ketentuan, dan diserahkan ke bagian penyimpanan atau distribusi untuk proses selanjutnya.\"]', '2026-07-25 00:43:36', '2026-07-25 00:51:30'),
(2663, 3228, 'aktivitas', '[{\"sub_judul\":\"Persiapan Produksi\",\"deskripsi\":\"Melakukan pemeriksaan terhadap jadwal produksi, ketersediaan bahan baku, kondisi mesin, peralatan produksi, serta kelengkapan dokumen kerja sebelum proses produksi dimulai. Seluruh persiapan harus dipastikan sesuai dengan standar yang berlaku agar proses produksi dapat berjalan tanpa kendala.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pemeriksaan Bahan Baku\",\"deskripsi\":\"Melakukan inspeksi terhadap seluruh bahan baku yang diterima dengan memeriksa jumlah, kondisi fisik, masa simpan, dan kesesuaian spesifikasi. Bahan baku yang tidak memenuhi standar harus dipisahkan dan dilaporkan kepada bagian terkait untuk tindak lanjut.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pelaksanaan Proses Produksi\",\"deskripsi\":\"Mengoperasikan mesin dan melaksanakan proses produksi sesuai instruksi kerja, parameter mesin, serta standar operasional yang telah ditetapkan. Operator wajib mencatat setiap aktivitas produksi dan melaporkan apabila terjadi penyimpangan selama proses berlangsung.\",\"pic\":\"ICT MD\"},{\"sub_judul\":\"Pemeriksaan Kualitas Produk\",\"deskripsi\":\"Melakukan pemeriksaan terhadap produk yang sedang diproses maupun produk jadi untuk memastikan ukuran, berat, fungsi, tampilan, dan spesifikasi lainnya telah memenuhi standar mutu perusahaan. Hasil pemeriksaan didokumentasikan sebagai bagian dari rekaman mutu.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pengemasan dan Penyimpanan Produk\",\"deskripsi\":\"Produk yang telah dinyatakan memenuhi standar kualitas dikemas sesuai ketentuan perusahaan, diberi identitas produk, nomor batch, dan tanggal produksi, kemudian disimpan pada area penyimpanan sesuai prosedur agar kualitas produk tetap terjaga hingga proses distribusi.\",\"pic\":\"ICT MD\"}]', '2026-07-25 00:55:05', '2026-07-25 00:56:35'),
(2664, 3228, 'lampiran', '[{\"judul\":\"Form Pemeriksaan Bahan Baku\",\"keterangan\":\"Digunakan untuk mencatat hasil inspeksi bahan baku sebelum digunakan dalam proses produksi, meliputi jumlah, kondisi fisik, spesifikasi, dan status kelayakan.\",\"gambar\":null},{\"judul\":\"Checklist Persiapan Mesin Produksi\",\"keterangan\":\"Berisi daftar pemeriksaan kondisi mesin, kebersihan area kerja, fungsi peralatan, serta kesiapan operator sebelum produksi dimulai.\",\"gambar\":null},{\"judul\":\"Form Monitoring Produksi Harian\",\"keterangan\":\"Digunakan untuk mencatat waktu produksi, jumlah output, penggunaan bahan baku, waktu henti mesin, dan kendala yang terjadi selama proses produksi.\",\"gambar\":null},{\"judul\":\"Form Hasil Pemeriksaan Quality Control\",\"keterangan\":\"Berisi hasil pemeriksaan kualitas produk pada setiap tahap produksi beserta keputusan lulus atau tidak lulus berdasarkan standar mutu perusahaan.\",\"gambar\":null}]', '2026-07-25 00:55:05', '2026-07-25 00:58:04'),
(2665, 3228, 'jsa_checklist', '[]', '2026-07-25 01:01:22', '2026-07-25 01:01:22'),
(2666, 2183, 'jsa_checklist', '[]', '2026-07-25 01:07:39', '2026-07-25 01:07:39'),
(2667, 3229, 'aktivitas', '[{\"sub_judul\":\"Persiapan Handover\",\"deskripsi\":\"Pemberi handover menyiapkan seluruh aset, dokumen, akun, serta informasi pekerjaan yang akan diserahterimakan dan memastikan seluruh data telah lengkap\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pemeriksaan Kelengkapan\",\"deskripsi\":\"Melakukan pemeriksaan terhadap aset, dokumen, akun, lisensi, maupun\\r\\npekerjaan yang akan diserahterimakan berdasarkan checklist handover.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pelaksanaan Handover\",\"deskripsi\":\"Melaksanakan proses serah terima aset, pekerjaan, dan informasi kepada\\r\\npenerima serta memberikan penjelasan mengenai kondisi dan status\\r\\npekerjaan.\",\"pic\":\"ICT MD\"},{\"sub_judul\":\"Verifikasi Hasil Handover\",\"deskripsi\":\"Penerima melakukan verifikasi terhadap seluruh aset, dokumen, maupun\\r\\npekerjaan yang diterima untuk memastikan kesesuaian dengan checklist\\r\\nhandover.\",\"pic\":\"ICT\"}]', '2026-07-25 01:09:44', '2026-07-25 01:11:11'),
(2668, 3229, 'jsa_checklist', '[]', '2026-07-25 01:16:49', '2026-07-25 01:16:49'),
(2679, 3232, 'tujuan', '[\"Menetapkan tata cara pelaporan insiden secara sistematis, cepat, dan akurat agar setiap kejadian yang berhubungan dengan keselamatan, kesehatan kerja, maupun lingkungan dapat segera ditangani serta didokumentasikan dengan baik.\",\"Memastikan seluruh insiden, kecelakaan kerja, kejadian nyaris celaka (near miss), kerusakan aset, maupun kejadian yang berdampak terhadap lingkungan dilaporkan sesuai prosedur perusahaan sehingga dapat dilakukan investigasi dan tindakan perbaikan secara tepat.\",\"Meningkatkan efektivitas pengelolaan risiko melalui identifikasi penyebab insiden, analisis akar penyebab (root cause analysis), serta penerapan tindakan korektif dan tindakan pencegahan untuk mengurangi kemungkinan terulangnya kejadian serupa.\",\"Memenuhi persyaratan peraturan perundang-undangan, kebijakan perusahaan, serta standar Sistem Manajemen Keselamatan, Kesehatan Kerja, dan Lingkungan (SHE) terkait pelaporan dan investigasi insiden.\",\"Membangun budaya pelaporan yang terbuka, bertanggung jawab, dan berorientasi pada perbaikan berkelanjutan sehingga seluruh pekerja memiliki kesadaran untuk melaporkan setiap kondisi maupun tindakan yang berpotensi menimbulkan kecelakaan kerja.\"]', '2026-07-25 02:30:38', '2026-07-25 02:30:59'),
(2680, 3232, 'ruang_lingkup', '[\"SOP ini berlaku bagi seluruh karyawan perusahaan, tenaga kerja kontraktor, vendor, tamu, maupun pihak lain yang melakukan aktivitas di area operasional perusahaan.\",\"Mencakup pelaporan seluruh jenis insiden, termasuk kecelakaan kerja (Lost Time Injury), cedera ringan, kerusakan peralatan, kerusakan fasilitas, tumpahan material, pencemaran lingkungan, kebakaran, kejadian nyaris celaka (Near Miss), serta kondisi dan tindakan tidak aman (Unsafe Condition dan Unsafe Action).\",\"Berlaku untuk seluruh area operasional perusahaan, termasuk area tambang, workshop, gudang, kantor, jalan angkut (haul road), stockpile, crushing plant, disposal, jetty, dan fasilitas pendukung lainnya.\",\"Meliputi tahapan pelaporan awal, pengamanan lokasi kejadian, pemberitahuan kepada atasan, investigasi insiden, penyusunan laporan, penetapan tindakan korektif, verifikasi penyelesaian tindakan, hingga proses dokumentasi dan pengarsipan laporan.\",\"SOP ini menjadi acuan bagi seluruh unit kerja dalam melaksanakan pelaporan dan penanganan insiden secara konsisten sebagai bagian dari penerapan Sistem Manajemen SHE perusahaan.\"]', '2026-07-25 02:30:38', '2026-07-25 02:31:27'),
(2681, 3232, 'referensi', '[\"Kebijakan Keselamatan, Kesehatan Kerja, dan Lingkungan (SHE Policy) Perusahaan.\",\"Sistem Manajemen Keselamatan Pertambangan (SMKP) Minerba atau sistem manajemen keselamatan yang diterapkan perusahaan.\",\"Prosedur Investigasi Insiden dan Analisis Akar Penyebab (Root Cause Analysis).\",\"Peraturan perundang-undangan yang mengatur keselamatan dan kesehatan kerja serta keselamatan operasi pertambangan yang berlaku.\"]', '2026-07-25 02:30:38', '2026-07-25 02:31:57'),
(2682, 3232, 'definisi', '[\"Insiden adalah setiap kejadian yang tidak direncanakan selama aktivitas kerja yang mengakibatkan atau berpotensi mengakibatkan cedera pada pekerja, kerusakan aset perusahaan, gangguan operasional, pencemaran lingkungan, maupun kerugian lainnya. Insiden mencakup kecelakaan kerja, near miss, kerusakan peralatan, kebakaran, tumpahan material, serta kejadian lain yang memiliki dampak terhadap aspek keselamatan, kesehatan kerja, maupun lingkungan.\",\"Near Miss adalah kejadian yang tidak diinginkan tetapi tidak mengakibatkan cedera, kerusakan, ataupun kerugian karena masih dapat dihindari. Walaupun tidak menimbulkan dampak langsung, setiap Near Miss wajib dilaporkan karena dapat menjadi indikator adanya potensi bahaya yang memerlukan tindakan pengendalian agar tidak berkembang menjadi kecelakaan kerja.\",\"Investigasi insiden merupakan proses pengumpulan informasi, pemeriksaan fakta, wawancara, analisis data, dan identifikasi penyebab utama suatu insiden untuk mengetahui akar penyebab kejadian. Hasil investigasi digunakan sebagai dasar dalam menetapkan tindakan korektif dan tindakan pencegahan guna mengurangi kemungkinan terulangnya insiden serupa.\",\"Tindakan korektif adalah upaya yang dilakukan untuk menghilangkan penyebab suatu insiden yang telah terjadi, sedangkan tindakan pencegahan merupakan langkah yang diterapkan untuk mengurangi atau menghilangkan potensi terjadinya insiden pada masa mendatang. Kedua tindakan tersebut harus didokumentasikan, dipantau pelaksanaannya, dan diverifikasi efektivitasnya.\",\"Pelapor insiden adalah setiap pekerja, kontraktor, atau pihak lain yang mengetahui atau menyaksikan suatu insiden maupun kondisi berbahaya di lingkungan kerja. Pelapor berkewajiban memberikan informasi yang benar, lengkap, dan tepat waktu kepada atasan langsung atau Departemen SHE sesuai prosedur perusahaan.\"]', '2026-07-25 02:30:38', '2026-07-25 02:32:41'),
(2683, 3232, 'aktivitas', '[{\"sub_judul\":\"Pelaporan Awal Insiden\",\"deskripsi\":\"Pekerja yang mengalami atau menyaksikan insiden wajib segera melaporkan kejadian kepada atasan langsung atau SHE Officer sesegera mungkin setelah kondisi dinyatakan aman. Informasi yang disampaikan sekurang-kurangnya meliputi waktu kejadian, lokasi, jenis insiden, pihak yang terlibat, serta kondisi awal di lokasi kejadian.\",\"pic\":\"SHE Officer\"},{\"sub_judul\":\"Pengamanan Lokasi Kejadian\",\"deskripsi\":\"Supervisor bersama SHE Officer melakukan pengamanan lokasi insiden untuk mencegah bertambahnya korban maupun kerusakan. Area kejadian diberi pembatas, akses dibatasi hanya untuk personel yang berwenang, dan kondisi lokasi dipertahankan apabila diperlukan untuk proses investigasi.\",\"pic\":\"SHE Officer\"},{\"sub_judul\":\"Investigasi Insiden\",\"deskripsi\":\"Tim investigasi melakukan pengumpulan bukti, dokumentasi, wawancara saksi, pemeriksaan lokasi, serta analisis penyebab insiden menggunakan metode investigasi yang berlaku di perusahaan. Seluruh hasil investigasi dituangkan ke dalam laporan resmi sebagai dasar penentuan tindakan perbaikan.\",\"pic\":\"SHE Officer\"},{\"sub_judul\":\"Pendataan\",\"deskripsi\":\"Berdasarkan hasil investigasi, unit kerja terkait menyusun rencana tindakan korektif dan tindakan pencegahan untuk menghilangkan penyebab insiden. Seluruh tindakan harus memiliki penanggung jawab, target penyelesaian, serta dilakukan pemantauan hingga dinyatakan selesai.\",\"pic\":\"SHE Officer\"},{\"sub_judul\":\"Dokumentasi\",\"deskripsi\":\"Seluruh laporan insiden, hasil investigasi, tindakan korektif, dokumentasi pendukung, serta bukti penyelesaian diarsipkan oleh Departemen SHE sebagai bagian dari sistem manajemen perusahaan. Data insiden dievaluasi secara berkala untuk mengidentifikasi tren, mengevaluasi efektivitas pengendalian risiko, serta menjadi dasar peningkatan program keselamatan kerja.\",\"pic\":\"SHE\"}]', '2026-07-25 02:32:56', '2026-07-25 02:34:44'),
(2684, 3232, 'lampiran', '[{\"judul\":\"Pengecekan APD\",\"keterangan\":\"Proses pengecekan apd\",\"gambar\":\"lampiran\\/SHE\\/SOP\\/img_6a6420e392443.png\"}]', '2026-07-25 02:32:56', '2026-07-25 02:35:46'),
(2685, 3233, 'analisa', '[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan dan pastikan mengganti peralatan yang rusak atau tidak layak pakai, sehingga akan di gunakan peralatan yang sesuai fungsi dan spesifikasinya\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}]', '2026-07-25 03:19:39', '2026-07-25 03:19:39'),
(2686, 3233, 'apd', '[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"]', '2026-07-25 03:19:39', '2026-07-25 03:19:39'),
(2687, 3233, 'catatan_revisi', '[{\"no_rev\":1,\"tanggal\":\"2026-07-21\",\"halaman\":\"1\",\"catatan\":\"Penambahan Lokasi Kerja\"},{\"no_rev\":2,\"tanggal\":\"2026-07-23\",\"halaman\":\"2\",\"catatan\":\"Perubahan standar prosedur kerja\"},{\"no_rev\":3,\"tanggal\":\"2026-07-25\",\"halaman\":\"2\",\"catatan\":\"pergantian peninjau & pengesahan\"}]', '2026-07-25 03:19:39', '2026-07-25 03:21:48'),
(2688, 3233, 'form_tgl_efektif', '\"2026-07-22\"', '2026-07-25 03:19:39', '2026-07-25 03:19:39'),
(2689, 3233, 'jsa_checklist', '{\"L0-B0-P0\":\"check\",\"L0-B0-P1\":\"check\",\"L0-B0-P2\":\"check\",\"L0-B1-P0\":\"check\",\"L0-B1-P1\":\"check\",\"L0-B1-P2\":\"check\",\"L0-B2-P0\":\"check\",\"L1-B0-P0\":\"check\",\"L1-B0-P1\":\"check\",\"L1-B0-P2\":\"check\",\"L1-B1-P0\":\"check\",\"L1-B1-P1\":\"check\",\"L1-B1-P2\":\"check\",\"L1-B2-P0\":\"check\",\"L2-B0-P0\":\"check\",\"L2-B0-P1\":\"check\",\"L2-B0-P2\":\"check\",\"L2-B1-P0\":\"check\",\"L2-B2-P0\":\"check\",\"L2-B2-P1\":\"check\",\"L2-B2-P2\":\"check\",\"L3-B0-P0\":\"check\",\"L3-B0-P1\":\"check\",\"L3-B0-P2\":\"check\",\"L3-B0-P3\":\"check\",\"L3-B1-P0\":\"check\",\"L3-B1-P1\":\"check\",\"L3-B1-P2\":\"check\",\"L3-B1-P3\":\"check\"}', '2026-07-25 03:19:39', '2026-07-25 03:19:39'),
(2690, 3233, 'lokasi_kerja', '\"View Point\"', '2026-07-25 03:19:39', '2026-07-25 03:19:39'),
(2691, 3233, 'tools', '[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]', '2026-07-25 03:19:39', '2026-07-25 03:19:39'),
(2699, 3232, 'jsa_checklist', '[]', '2026-07-25 03:30:23', '2026-07-25 03:30:23'),
(3681, 3952, 'tujuan', '[\"Menetapkan tata cara pelaksanaan proses handover perangkat, pekerjaan, maupun dokumen agar berjalan tertib, terdokumentasi, dan dapat dipertanggungjawabkan.\",\"Memastikan seluruh aset, informasi, dan tanggung jawab telah diserahkan secara lengkap kepada pihak penerima.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\"]', '2026-07-28 00:30:24', '2026-07-28 00:30:49'),
(3682, 3952, 'ruang_lingkup', '[\"SOP ini berlaku untuk seluruh proses handover perangkat IT, dokumen, akun sistem, dan pekerjaan yang dikelola oleh Departemen ICT.\",\"SOP ini diterapkan pada kegiatan serah terima antar personel, antar shift, maupun pada saat mutasi, cuti panjang, resign, atau pergantian PIC.\",\"SOP ini mencakup proses persiapan, pemeriksaan, verifikasi, dokumentasi, hingga persetujuan handover.\",\"SOP ini berlaku bagi seluruh karyawan, kontraktor, maupun pihak ketiga yang terlibat dalam proses handover\"]', '2026-07-28 00:30:24', '2026-07-28 00:31:15'),
(3683, 3952, 'referensi', '[\"Kebijakan Pengelolaan Aset Teknologi Informasi PT PPA\",\"Standar Operasional Departemen ICT mengenai Manajemen Aset IT.\",\"Peraturan Perusahaan terkait Pengelolaan Dokumen dan Serah Terima Aset.\",\"ISO 9001:2015 \\u2013 Quality Management System.\",\"ISO\\/IEC 27001 \\u2013 Information Security Management System.\"]', '2026-07-28 00:30:24', '2026-07-28 00:31:49'),
(3684, 3952, 'definisi', '[\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Penerima Handover adalah personel yang menerima aset, dokumen, pekerjaan, atau tanggung jawab serta bertanggung jawab atas pengelolaannya setelah proses serah terima selesai.\",\"Checklist Handover adalah daftar pemeriksaan yang digunakan untuk memastikan seluruh item yang diserahterimakan telah lengkap dan sesuai.\",\"Berita Acara Serah Terima (BAST) adalah dokumen resmi yang menjadi bukti telah dilaksanakannya proses handover antara kedua belah pihak\"]', '2026-07-28 00:30:24', '2026-07-28 00:32:17'),
(3685, 3952, 'aktivitas', '[{\"sub_judul\":\"Persiapan Handover\",\"deskripsi\":\"Pemberi handover menyiapkan seluruh aset, dokumen, akun, serta informasi\\r\\npekerjaan yang akan diserahterimakan dan memastikan seluruh data telah\\r\\nlengkap.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pemeriksaan Kelengkapan\",\"deskripsi\":\"Melakukan pemeriksaan terhadap aset, dokumen, akun, lisensi, maupun\\r\\npekerjaan yang akan diserahterimakan berdasarkan checklist handover.\",\"pic\":\"Pemberi\\/Penerima Handover\"},{\"sub_judul\":\"Pelaksanaan Handover\",\"deskripsi\":\"Melaksanakan proses serah terima aset, pekerjaan, dan informasi kepada\\r\\npenerima serta memberikan penjelasan mengenai kondisi dan status\\r\\npekerjaan\",\"pic\":\"Pemberi Handover\"},{\"sub_judul\":\"Verifikasi Hasil Handover\",\"deskripsi\":\"Penerima melakukan verifikasi terhadap seluruh aset, dokumen, maupun\\r\\npekerjaan yang diterima untuk memastikan kesesuaian dengan checklist\\r\\nhandover\",\"pic\":\"Penerima Handover\"},{\"sub_judul\":\"Dokumentasi dan Persetujuan\",\"deskripsi\":\"Mengisi Berita Acara Serah Terima (BAST), memperoleh tanda tangan pihak\\r\\nterkait, serta mengarsipkan dokumen handover sebagai bukti administrasi\",\"pic\":\"ICT\"},{\"sub_judul\":\"Penutupan Proses\",\"deskripsi\":\"Melakukan pembaruan data inventaris, penyesuaian hak akses apabila diperlukan, serta menyatakan proses handover telah selesaI\",\"pic\":\"ICT\"}]', '2026-07-28 00:32:26', '2026-07-28 00:35:38'),
(3686, 3952, 'lampiran', '[{\"judul\":\"Form Checklist\",\"keterangan\":\"Daftar pemeriksaan yang digunakan untuk memastikan seluruh aset, dokumen, akun, dan pekerjaan\\r\\ntelah diserahterimakan secara lengkap.\",\"gambar\":null},{\"judul\":\"Berita Acara Serah Terima\",\"keterangan\":\"Dokumen resmi yang berisi informasi proses handover serta ditandatangani oleh pemberi, penerima, dan pihak yang berwenang sebagai bukti serah terima.\",\"gambar\":null},{\"judul\":\"Testing Foto\",\"keterangan\":\"LOGO SMARTPRO\",\"gambar\":\"lampiran\\/ICTMD\\/SOP\\/img_6a67f9a2bebf6.png\"}]', '2026-07-28 00:32:26', '2026-07-28 00:36:52'),
(4062, 4383, 'tujuan', '[\"Menjadi pedoman penggunaan radio HT agar komunikasi operasional berlangsung secara efektif, jelas, dan tepat sasaran.\",\"Meminimalkan kesalahan komunikasi yang dapat memengaruhi keselamatan kerja dan kelancaran operasional.\",\"Menjaga kondisi radio HT agar selalu siap digunakan melalui penggunaan dan penyimpanan yang benar.\",\"Meningkatkan disiplin dan kepatuhan seluruh pengguna terhadap prosedur komunikasi yang berlaku di perusahaan.\"]', '2026-07-31 03:48:42', '2026-07-31 03:49:40'),
(4063, 4383, 'ruang_lingkup', '[\"Pemeriksaan kondisi radio HT sebelum digunakan.\",\"Penggunaan radio HT untuk komunikasi operasional selama kegiatan kerja.\",\"Penanganan gangguan atau kerusakan radio HT selama penggunaan.\",\"Penyimpanan, pengisian daya, dan perawatan radio HT setelah selesai digunakan.\"]', '2026-07-31 03:48:42', '2026-07-31 03:50:02'),
(4064, 4383, 'referensi', '[\"Undang-Undang Republik Indonesia Nomor 1 Tahun 1970 tentang Keselamatan Kerja\",\"Peraturan Menteri Ketenagakerjaan Republik Indonesia yang mengatur Keselamatan dan Kesehatan Kerja (K3).\",\"Manual Book\\/Operation Manual Handy Talky sesuai tipe atau merek yang digunakan.\",\"Standar Operasional Prosedur (SOP) Komunikasi Operasional dan Keselamatan Kerja Perusahaan.\"]', '2026-07-31 03:48:42', '2026-07-31 03:53:05'),
(4065, 4383, 'definisi', '[\"Handy Talky (HT) adalah perangkat komunikasi radio dua arah yang digunakan untuk mendukung komunikasi suara secara langsung antar pengguna melalui frekuensi radio pada area operasional.\",\"Channel adalah frekuensi komunikasi yang telah ditentukan untuk digunakan oleh pengguna radio HT sesuai dengan kebutuhan operasional, sehingga komunikasi dapat berlangsung secara tertib dan tidak saling mengganggu.\",\"Push To Talk (PTT) adalah tombol pada radio HT yang digunakan untuk mengaktifkan transmisi suara. Pengguna harus menekan tombol PTT saat berbicara dan melepaskannya setelah selesai agar pengguna lain dapat melakukan komunikasi.\",\"Call Sign adalah identitas atau kode panggilan yang digunakan oleh setiap pengguna atau unit kerja saat berkomunikasi melalui radio HT untuk memudahkan identifikasi dan menghindari kesalahan penyampaian informasi.\"]', '2026-07-31 03:48:42', '2026-07-31 03:55:14');
INSERT INTO `document_contents` (`id`, `document_id`, `section_key`, `value_json`, `created_at`, `updated_at`) VALUES
(4066, 4383, 'aktivitas', '[{\"sub_judul\":\"Pemeriksaan Kondisi Radio\",\"deskripsi\":\"Memeriksa kondisi fisik radio HT, antena, baterai, dan tombol PTT untuk memastikan perangkat dalam kondisi baik sebelum digunakan.\",\"pic\":\"Pengguna Radio HT\"},{\"sub_judul\":\"Pemeriksaan Channel\",\"deskripsi\":\"Memastikan radio berada pada channel yang sesuai serta melakukan radio check untuk memastikan komunikasi berjalan dengan baik.\",\"pic\":\"Pengguna Radio HT\"},{\"sub_judul\":\"Penanganan Gangguan Komunikasi\",\"deskripsi\":\"Melakukan pemeriksaan awal apabila radio mengalami gangguan serta melaporkan kepada ICT MD apabila ditemukan kerusakan atau radio tidak berfungsi normal.\",\"pic\":\"Pengguna Radio HT \\/ ICT MD\"},{\"sub_judul\":\"Pemeriksaan dan Perbaikan Radio\",\"deskripsi\":\"Melakukan diagnosis, perbaikan, penggantian perangkat, atau konfigurasi radio HT apabila terdapat laporan kerusakan dari pengguna.\",\"pic\":\"ICT MD\"},{\"sub_judul\":\"Penyimpanan dan Pemeliharaan Radio HT\",\"deskripsi\":\"Melakukan pembersihan, pengisian daya baterai, penyimpanan radio HT, serta inspeksi berkala untuk memastikan perangkat selalu siap digunakan.\",\"pic\":\"ICT MD\"}]', '2026-07-31 03:56:06', '2026-07-31 04:01:07'),
(4067, 4383, 'lampiran', '[{\"judul\":\"Form Checklist Kondisi Radio HT\",\"keterangan\":\"Form yang digunakan untuk mencatat hasil pemeriksaan kondisi radio HT sebelum dan sesudah digunakan.\",\"gambar\":null},{\"judul\":\"Panduan Etika Komunikasi Radio HT\",\"keterangan\":\"Berisi tata cara berkomunikasi menggunakan radio HT, termasuk penggunaan call sign, prosedur pemanggilan, dan etika komunikasi.\",\"gambar\":null},{\"judul\":\"Daftar Channel Radio HT\",\"keterangan\":\"Dokumen yang memuat pembagian channel radio HT beserta fungsi atau area operasional masing-masing channel.\",\"gambar\":null}]', '2026-07-31 03:56:06', '2026-07-31 04:02:10'),
(4368, 4728, 'aktivitas', '[{\"sub_judul\":\"Pemeriksaan Kondisi Radio\",\"deskripsi\":\"Memeriksa kondisi fisik radio HT, antena, baterai, dan tombol PTT untuk memastikan perangkat dalam kondisi baik sebelum digunakan.\",\"pic\":\"Pengguna Radio HT\"},{\"sub_judul\":\"Pemeriksaan Channel\",\"deskripsi\":\"Memastikan radio berada pada channel yang sesuai serta melakukan radio check untuk memastikan komunikasi berjalan dengan baik.\",\"pic\":\"Pengguna Radio HT\"},{\"sub_judul\":\"Penanganan Gangguan Komunikasi\",\"deskripsi\":\"Melakukan pemeriksaan awal apabila radio mengalami gangguan serta melaporkan kepada ICT MD apabila ditemukan kerusakan atau radio tidak berfungsi normal.\",\"pic\":\"Pengguna Radio HT \\/ ICT MD\"},{\"sub_judul\":\"Pemeriksaan dan Perbaikan Radio\",\"deskripsi\":\"Melakukan diagnosis, perbaikan, penggantian perangkat, atau konfigurasi radio HT apabila terdapat laporan kerusakan dari pengguna.\",\"pic\":\"ICT MD\"},{\"sub_judul\":\"Penyimpanan dan Pemeliharaan Radio HT\",\"deskripsi\":\"Melakukan pembersihan, pengisian daya baterai, penyimpanan radio HT, serta inspeksi berkala untuk memastikan perangkat selalu siap digunakan.\",\"pic\":\"ICT MD\"}]', '2026-08-01 02:44:22', '2026-08-01 02:44:22'),
(4369, 4728, 'definisi', '[\"Handy Talky (HT) adalah perangkat komunikasi radio dua arah yang digunakan untuk mendukung komunikasi suara secara langsung antar pengguna melalui frekuensi radio pada area operasional.\",\"Channel adalah frekuensi komunikasi yang telah ditentukan untuk digunakan oleh pengguna radio HT sesuai dengan kebutuhan operasional, sehingga komunikasi dapat berlangsung secara tertib dan tidak saling mengganggu.\",\"Push To Talk (PTT) adalah tombol pada radio HT yang digunakan untuk mengaktifkan transmisi suara. Pengguna harus menekan tombol PTT saat berbicara dan melepaskannya setelah selesai agar pengguna lain dapat melakukan komunikasi.\",\"Call Sign adalah identitas atau kode panggilan yang digunakan oleh setiap pengguna atau unit kerja saat berkomunikasi melalui radio HT untuk memudahkan identifikasi dan menghindari kesalahan penyampaian informasi.\"]', '2026-08-01 02:44:22', '2026-08-01 02:44:22'),
(4370, 4728, 'lampiran', '[{\"judul\":\"Form Checklist Kondisi Radio HT\",\"keterangan\":\"Form yang digunakan untuk mencatat hasil pemeriksaan kondisi radio HT sebelum dan sesudah digunakan.\",\"gambar\":null},{\"judul\":\"Panduan Etika Komunikasi Radio HT\",\"keterangan\":\"Berisi tata cara berkomunikasi menggunakan radio HT, termasuk penggunaan call sign, prosedur pemanggilan, dan etika komunikasi.\",\"gambar\":null},{\"judul\":\"Daftar Channel Radio HT\",\"keterangan\":\"Dokumen yang memuat pembagian channel radio HT beserta fungsi atau area operasional masing-masing channel.\",\"gambar\":null}]', '2026-08-01 02:44:22', '2026-08-01 02:44:22'),
(4371, 4728, 'referensi', '[\"Undang-Undang Republik Indonesia Nomor 1 Tahun 1970 tentang Keselamatan Kerja\",\"Peraturan Menteri Ketenagakerjaan Republik Indonesia yang mengatur Keselamatan dan Kesehatan Kerja (K3).\",\"Manual Book\\/Operation Manual Handy Talky sesuai tipe atau merek yang digunakan.\",\"Standar Operasional Prosedur (SOP) Komunikasi Operasional dan Keselamatan Kerja Perusahaan.\"]', '2026-08-01 02:44:22', '2026-08-01 02:44:22'),
(4372, 4728, 'ruang_lingkup', '[\"Pemeriksaan kondisi radio HT sebelum digunakan.\",\"Penggunaan radio HT untuk komunikasi operasional selama kegiatan kerja.\",\"Penanganan gangguan atau kerusakan radio HT selama penggunaan.\",\"Penyimpanan, pengisian daya, dan perawatan radio HT setelah selesai digunakan.\"]', '2026-08-01 02:44:22', '2026-08-01 02:44:22'),
(4373, 4728, 'tujuan', '[\"Menjadi pedoman penggunaan radio HT agar komunikasi operasional berlangsung secara efektif, jelas, dan tepat sasaran.\",\"Meminimalkan kesalahan komunikasi yang dapat memengaruhi keselamatan kerja dan kelancaran operasional.\",\"Menjaga kondisi radio HT agar selalu siap digunakan melalui penggunaan dan penyimpanan yang benar.\",\"Meningkatkan disiplin dan kepatuhan seluruh pengguna terhadap prosedur komunikasi yang berlaku di perusahaan.\"]', '2026-08-01 02:44:22', '2026-08-01 02:44:22'),
(4374, 4728, 'catatan_revisi', '[{\"no_rev\":1,\"tanggal\":\"2026-08-01\",\"halaman\":\"5\",\"catatan\":\"Perubahan Approval Person\"}]', '2026-08-01 02:47:35', '2026-08-01 02:47:58'),
(4450, 4815, 'aktivitas', '[{\"sub_judul\":\"Persiapan Handover\",\"deskripsi\":\"Pemberi handover menyiapkan seluruh aset, dokumen, akun, serta informasi\\r\\npekerjaan yang akan diserahterimakan dan memastikan seluruh data telah\\r\\nlengkap.\",\"pic\":\"ICT MD\"},{\"sub_judul\":\"Pemeriksaan Kelengkapan\",\"deskripsi\":\"Melakukan pemeriksaan terhadap aset, dokumen, akun, lisensi, maupun\\r\\npekerjaan yang akan diserahterimakan berdasarkan checklist handover.\",\"pic\":\"Pemberi\\/Penerima Handover\"},{\"sub_judul\":\"Pelaksanaan Handover\",\"deskripsi\":\"Melaksanakan proses serah terima aset, pekerjaan, dan informasi kepada\\r\\npenerima serta memberikan penjelasan mengenai kondisi dan status\\r\\npekerjaan\",\"pic\":\"Pemberi Handover\"},{\"sub_judul\":\"Verifikasi Hasil Handover\",\"deskripsi\":\"Penerima melakukan verifikasi terhadap seluruh aset, dokumen, maupun\\r\\npekerjaan yang diterima untuk memastikan kesesuaian dengan checklist\\r\\nhandover\",\"pic\":\"Penerima Handover\"},{\"sub_judul\":\"Dokumentasi dan Persetujuan\",\"deskripsi\":\"Mengisi Berita Acara Serah Terima (BAST), memperoleh tanda tangan pihak\\r\\nterkait, serta mengarsipkan dokumen handover sebagai bukti administrasi\",\"pic\":\"ICT\"},{\"sub_judul\":\"Penutupan Proses\",\"deskripsi\":\"Melakukan pembaruan data inventaris, penyesuaian hak akses apabila diperlukan, serta menyatakan proses handover telah selesaI\",\"pic\":\"ICT\"}]', '2026-08-01 06:09:24', '2026-08-01 06:10:04'),
(4451, 4815, 'definisi', '[\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Penerima Handover adalah personel yang menerima aset, dokumen, pekerjaan, atau tanggung jawab serta bertanggung jawab atas pengelolaannya setelah proses serah terima selesai.\",\"Checklist Handover adalah daftar pemeriksaan yang digunakan untuk memastikan seluruh item yang diserahterimakan telah lengkap dan sesuai.\",\"Berita Acara Serah Terima (BAST) adalah dokumen resmi yang menjadi bukti telah dilaksanakannya proses handover antara kedua belah pihak\"]', '2026-08-01 06:09:24', '2026-08-01 06:09:24'),
(4452, 4815, 'lampiran', '[{\"judul\":\"Form Checklist\",\"keterangan\":\"Daftar pemeriksaan yang digunakan untuk memastikan seluruh aset, dokumen, akun, dan pekerjaan\\r\\ntelah diserahterimakan secara lengkap.\",\"gambar\":null},{\"judul\":\"Berita Acara Serah Terima\",\"keterangan\":\"Dokumen resmi yang berisi informasi proses handover serta ditandatangani oleh pemberi, penerima, dan pihak yang berwenang sebagai bukti serah terima.\",\"gambar\":null},{\"judul\":\"Testing Foto\",\"keterangan\":\"LOGO SMARTPRO\",\"gambar\":\"lampiran\\/ICTMD\\/SOP\\/img_6a67f9a2bebf6.png\"}]', '2026-08-01 06:09:24', '2026-08-01 06:09:24'),
(4453, 4815, 'referensi', '[\"Kebijakan Pengelolaan Aset Teknologi Informasi PT PPA\",\"Standar Operasional Departemen ICT mengenai Manajemen Aset IT.\",\"Peraturan Perusahaan terkait Pengelolaan Dokumen dan Serah Terima Aset.\",\"ISO 9001:2015 \\u2013 Quality Management System.\",\"ISO\\/IEC 27001 \\u2013 Information Security Management System.\"]', '2026-08-01 06:09:24', '2026-08-01 06:09:24'),
(4454, 4815, 'ruang_lingkup', '[\"SOP ini berlaku untuk seluruh proses handover perangkat IT, dokumen, akun sistem, dan pekerjaan yang dikelola oleh Departemen ICT.\",\"SOP ini diterapkan pada kegiatan serah terima antar personel, antar shift, maupun pada saat mutasi, cuti panjang, resign, atau pergantian PIC.\",\"SOP ini mencakup proses persiapan, pemeriksaan, verifikasi, dokumentasi, hingga persetujuan handover.\",\"SOP ini berlaku bagi seluruh karyawan, kontraktor, maupun pihak ketiga yang terlibat dalam proses handover\"]', '2026-08-01 06:09:24', '2026-08-01 06:09:24'),
(4455, 4815, 'tujuan', '[\"Menetapkan tata cara pelaksanaan proses handover perangkat, pekerjaan, maupun dokumen agar berjalan tertib, terdokumentasi, dan dapat dipertanggungjawabkan.\",\"Memastikan seluruh aset, informasi, dan tanggung jawab telah diserahkan secara lengkap kepada pihak penerima.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\"]', '2026-08-01 06:09:24', '2026-08-01 06:09:24'),
(4456, 4815, 'catatan_revisi', '[{\"no_rev\":1,\"tanggal\":\"2026-08-01\",\"halaman\":\"2\",\"catatan\":\"Perubahan PIC\"},{\"no_rev\":2,\"tanggal\":\"2026-08-01\",\"halaman\":\"3\",\"catatan\":\"Penyesuain major\"}]', '2026-08-01 06:10:25', '2026-08-01 06:14:08'),
(4832, 5247, 'tujuan', '[\"Menetapkan tata cara pelaksanaan proses handover perangkat, pekerjaan, maupun dokumen agar berjalan tertib, terdokumentasi, dan dapat dipertanggungjawabkan.\",\"Menjadi pedoman penggunaan radio HT agar komunikasi operasional berlangsung secara efektif, jelas, dan tepat sasaran.\"]', '2026-08-03 01:11:42', '2026-08-03 01:11:43'),
(4833, 5247, 'ruang_lingkup', '[\"SOP ini berlaku untuk seluruh proses handover perangkat IT, dokumen, akun sistem, dan pekerjaan yang dikelola oleh Departemen ICT.\",\"Pemeriksaan kondisi radio HT sebelum digunakan.\",\"Lorem ipsum dolor sit amet\"]', '2026-08-03 01:11:42', '2026-08-03 01:11:50'),
(4834, 5247, 'referensi', '[\"ISO 9001:2015 Sistem Manajemen Mutu\",\"ISO 14001:2015 Sistem Manajemen Lingkungan\",\"ISO 45001:2018 Sistem Manajemen K3\",\"SMKP Minerba (Permen ESDM No. 26\\/2018)\"]', '2026-08-03 01:11:42', '2026-08-03 01:11:58'),
(4835, 5247, 'definisi', '[\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Handy Talky (HT) adalah perangkat komunikasi radio dua arah yang digunakan untuk mendukung komunikasi suara secara langsung antar pengguna melalui frekuensi radio pada area operasional.\",\"Lorem ipsum dolor sit amet Lorem ipsum dolor sit amet Lorem ipsum dolor sit amet Lorem ipsum dolor sit amet Lorem ipsum dolor sit amet Lorem ipsum dolor sit amet\"]', '2026-08-03 01:11:42', '2026-08-03 01:12:05'),
(4836, 5247, 'aktivitas', '[{\"sub_judul\":\"Persiapan Handover\",\"deskripsi\":\"Lorem Ipsum dolor sit amet Lorem Ipsum dolor sit amet Lorem Ipsum dolor sit amet Lorem Ipsum dolor sit amet Lorem Ipsum dolor sit amet Lorem Ipsum dolor sit amet Lorem Ipsum dolor sit amet Lorem Ipsum dolor sit amet\",\"pic\":\"ICT\"}]', '2026-08-03 01:12:10', '2026-08-03 01:12:23'),
(4837, 5247, 'lampiran', NULL, '2026-08-03 01:12:10', '2026-08-03 01:12:10'),
(5063, 5506, 'lokasi_kerja', '\"ckmela\"', '2026-08-03 02:24:21', '2026-08-03 02:24:21'),
(5064, 5506, 'apd', '[\"ec\"]', '2026-08-03 02:24:21', '2026-08-03 02:24:23'),
(5065, 5506, 'tools', '[\"dwa\"]', '2026-08-03 02:24:22', '2026-08-03 02:24:24'),
(5066, 5506, 'form_tgl_efektif', '\"2026-08-03\"', '2026-08-03 02:24:22', '2026-08-03 02:24:27'),
(5444, 5941, 'tujuan', '[\"ac\"]', '2026-08-03 03:13:56', '2026-08-03 03:13:56'),
(5445, 5941, 'ruang_lingkup', '[\"cas\"]', '2026-08-03 03:13:56', '2026-08-03 03:13:58'),
(5446, 5941, 'referensi', '[\"cs\"]', '2026-08-03 03:13:56', '2026-08-03 03:14:01'),
(5447, 5941, 'definisi', '[\"cs\"]', '2026-08-03 03:13:56', '2026-08-03 03:14:02'),
(5448, 5941, 'aktivitas', '[{\"sub_judul\":\"xa\",\"deskripsi\":\"cs\",\"pic\":\"cs\"}]', '2026-08-03 03:14:07', '2026-08-03 03:14:08'),
(5449, 5941, 'lampiran', '[{\"judul\":\"cs\",\"keterangan\":\"sa\",\"gambar\":null}]', '2026-08-03 03:14:07', '2026-08-03 03:14:23'),
(6390, 7260, 'tujuan', '[\"L\"]', '2026-08-03 15:07:41', '2026-08-03 15:07:46'),
(6391, 7260, 'ruang_lingkup', '[\"L\"]', '2026-08-03 15:07:41', '2026-08-03 15:07:44'),
(6392, 7260, 'referensi', '[\"K\"]', '2026-08-03 15:07:41', '2026-08-03 15:07:43'),
(6393, 7260, 'definisi', '[\"L\"]', '2026-08-03 15:07:41', '2026-08-03 15:07:41'),
(6813, 7260, 'aktivitas', '[]', '2026-08-03 15:41:22', '2026-08-03 15:41:22'),
(6814, 7260, 'lampiran', NULL, '2026-08-03 15:41:22', '2026-08-03 15:41:22'),
(6989, 8216, 'tujuan', '[\"SAC\"]', '2026-08-04 00:41:39', '2026-08-04 00:41:39'),
(6990, 8216, 'ruang_lingkup', '[\"SCA\"]', '2026-08-04 00:41:39', '2026-08-04 00:41:40'),
(6991, 8216, 'referensi', '[\"C\"]', '2026-08-04 00:41:39', '2026-08-04 00:41:41'),
(6992, 8216, 'definisi', '[\"DWF\"]', '2026-08-04 00:41:39', '2026-08-04 00:41:43'),
(6993, 8216, 'aktivitas', '[]', '2026-08-04 00:42:41', '2026-08-04 00:42:41'),
(6994, 8216, 'lampiran', NULL, '2026-08-04 00:42:41', '2026-08-04 00:42:41'),
(7204, 8536, 'analisa', '[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan dan pastikan mengganti peralatan yang rusak atau tidak layak pakai, sehingga akan di gunakan peralatan yang sesuai fungsi dan spesifikasinya\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}]', '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(7205, 8536, 'apd', '[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"]', '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(7206, 8536, 'catatan_revisi', '[{\"no_rev\":1,\"tanggal\":\"2026-07-21\",\"halaman\":\"1\",\"catatan\":\"Penambahan Lokasi Kerja\"},{\"no_rev\":2,\"tanggal\":\"2026-07-23\",\"halaman\":\"2\",\"catatan\":\"Perubahan standar prosedur kerja\"},{\"no_rev\":3,\"tanggal\":\"2026-07-25\",\"halaman\":\"2\",\"catatan\":\"pergantian peninjau & pengesahan\"}]', '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(7207, 8536, 'form_tgl_efektif', '\"2026-07-22\"', '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(7208, 8536, 'jsa_checklist', '{\"L0-B0-P0\":\"check\",\"L0-B0-P1\":\"check\",\"L0-B0-P2\":\"check\",\"L0-B1-P0\":\"check\",\"L0-B1-P1\":\"check\",\"L0-B1-P2\":\"check\",\"L0-B2-P0\":\"check\",\"L1-B0-P0\":\"check\",\"L1-B0-P1\":\"check\",\"L1-B0-P2\":\"check\",\"L1-B1-P0\":\"check\",\"L1-B1-P1\":\"check\",\"L1-B1-P2\":\"check\",\"L1-B2-P0\":\"check\",\"L2-B0-P0\":\"check\",\"L2-B0-P1\":\"check\",\"L2-B0-P2\":\"check\",\"L2-B1-P0\":\"check\",\"L2-B2-P0\":\"check\",\"L2-B2-P1\":\"check\",\"L2-B2-P2\":\"check\",\"L3-B0-P0\":\"check\",\"L3-B0-P1\":\"check\",\"L3-B0-P2\":\"check\",\"L3-B0-P3\":\"check\",\"L3-B1-P0\":\"check\",\"L3-B1-P1\":\"check\",\"L3-B1-P2\":\"check\",\"L3-B1-P3\":\"check\"}', '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(7209, 8536, 'lokasi_kerja', '\"View Point\"', '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(7210, 8536, 'tools', '[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]', '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(7445, 8910, 'analisa', '[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan dan pastikan mengganti peralatan yang rusak atau tidak layak pakai, sehingga akan di gunakan peralatan yang sesuai fungsi dan spesifikasinya\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}]', '2026-08-04 01:49:24', '2026-08-04 01:49:24'),
(7446, 8910, 'apd', '[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"]', '2026-08-04 01:49:24', '2026-08-04 01:49:24'),
(7447, 8910, 'catatan_revisi', '[{\"no_rev\":1,\"tanggal\":\"2026-07-21\",\"halaman\":\"1\",\"catatan\":\"Penambahan Lokasi Kerja\"},{\"no_rev\":2,\"tanggal\":\"2026-07-23\",\"halaman\":\"2\",\"catatan\":\"Perubahan standar prosedur kerja\"},{\"no_rev\":3,\"tanggal\":\"2026-07-25\",\"halaman\":\"2\",\"catatan\":\"pergantian peninjau & pengesahan\"}]', '2026-08-04 01:49:24', '2026-08-04 01:49:24'),
(7448, 8910, 'form_tgl_efektif', '\"2026-07-22\"', '2026-08-04 01:49:24', '2026-08-04 01:49:24'),
(7449, 8910, 'jsa_checklist', '{\"L0-B0-P0\":\"check\",\"L0-B0-P1\":\"check\",\"L0-B0-P2\":\"check\",\"L0-B1-P0\":\"check\",\"L0-B1-P1\":\"check\",\"L0-B1-P2\":\"check\",\"L0-B2-P0\":\"check\",\"L1-B0-P0\":\"check\",\"L1-B0-P1\":\"check\",\"L1-B0-P2\":\"check\",\"L1-B1-P0\":\"check\",\"L1-B1-P1\":\"check\",\"L1-B1-P2\":\"check\",\"L1-B2-P0\":\"check\",\"L2-B0-P0\":\"check\",\"L2-B0-P1\":\"check\",\"L2-B0-P2\":\"check\",\"L2-B1-P0\":\"check\",\"L2-B2-P0\":\"check\",\"L2-B2-P1\":\"check\",\"L2-B2-P2\":\"check\",\"L3-B0-P0\":\"check\",\"L3-B0-P1\":\"check\",\"L3-B0-P2\":\"check\",\"L3-B0-P3\":\"check\",\"L3-B1-P0\":\"check\",\"L3-B1-P1\":\"check\",\"L3-B1-P2\":\"check\",\"L3-B1-P3\":\"check\"}', '2026-08-04 01:49:24', '2026-08-04 01:49:24'),
(7450, 8910, 'lokasi_kerja', '\"View Point\"', '2026-08-04 01:49:24', '2026-08-04 01:49:24'),
(7451, 8910, 'tools', '[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]', '2026-08-04 01:49:24', '2026-08-04 01:49:24');

-- --------------------------------------------------------

--
-- Table structure for table `document_feedback`
--

CREATE TABLE `document_feedback` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `feedback_number` varchar(30) NOT NULL,
  `document_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `isi` text NOT NULL,
  `status` enum('baru','dibaca','diadopsi','ditolak') NOT NULL DEFAULT 'baru',
  `balasan` text DEFAULT NULL,
  `replied_by` bigint(20) UNSIGNED DEFAULT NULL,
  `replied_at` timestamp NULL DEFAULT NULL,
  `revision_document_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `document_feedback`
--

INSERT INTO `document_feedback` (`id`, `feedback_number`, `document_id`, `user_id`, `isi`, `status`, `balasan`, `replied_by`, `replied_at`, `revision_document_id`, `created_at`, `updated_at`) VALUES
(34, 'MSK-2026-0001', 4383, 6, 'UJI E2E: rambu simpang tak terbaca malam hari.', 'dibaca', NULL, NULL, NULL, NULL, '2026-08-03 06:38:40', '2026-08-03 07:54:34'),
(88, 'MSK-2026-0002', 4383, 6, 'jelek bro bro', 'ditolak', 'oke', 3, '2026-08-03 07:56:50', NULL, '2026-08-03 07:54:04', '2026-08-03 07:56:50'),
(89, 'MSK-2026-0003', 2183, 6, 'jelek, ulng', 'dibaca', NULL, NULL, NULL, NULL, '2026-08-03 07:56:06', '2026-08-03 07:56:16');

-- --------------------------------------------------------

--
-- Table structure for table `document_types`
--

CREATE TABLE `document_types` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `code` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `schema_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`schema_json`)),
  `class` enum('inti','independen','lintas') NOT NULL DEFAULT 'inti',
  `scope` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `document_types`
--

INSERT INTO `document_types` (`id`, `code`, `name`, `schema_json`, `class`, `scope`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'SOP', 'Standard Operating Procedure', '{\"doc_type\":\"SOP\",\"doc_type_label\":\"STANDARD OPERATING PROCEDURE\",\"header\":\"_kop\",\"footer\":\"_footer\",\"footer_text\":\"Dokumen elektronik ini merupakan dokumen tidak terkendali apabila dicetak.\",\"approval_page\":\"_pengesahan\",\"steps\":[{\"step\":1,\"title\":\"Tujuan, Ruang Lingkup, Referensi & Definisi\",\"sections\":[{\"key\":\"tujuan\",\"label\":\"I. TUJUAN\",\"type\":\"rich_list\",\"auto_number\":\"1.\",\"min_items\":1,\"placeholder\":\"Masukkan poin tujuan...\"},{\"key\":\"ruang_lingkup\",\"label\":\"II. RUANG LINGKUP\",\"type\":\"rich_list\",\"auto_number\":\"2.\",\"min_items\":1,\"placeholder\":\"Masukkan poin ruang lingkup...\"},{\"key\":\"referensi\",\"label\":\"III. REFERENSI\",\"type\":\"reference_picker\",\"auto_number\":\"3.\",\"allow_add\":true,\"placeholder\":\"Masukkan referensi...\",\"suggestions\":[\"ISO 9001:2015 Sistem Manajemen Mutu\",\"ISO 45001:2018 Sistem Manajemen K3\",\"ISO 14001:2015 Sistem Manajemen Lingkungan\",\"SMKP Minerba (Permen ESDM No. 26\\/2018)\",\"UU No. 1 Tahun 1970 tentang Keselamatan Kerja\"]},{\"key\":\"definisi\",\"label\":\"IV. DEFINISI\",\"type\":\"rich_list\",\"auto_number\":\"4.\",\"placeholder\":\"Masukkan definisi...\"}]},{\"step\":2,\"title\":\"Aktivitas, Lampiran & Verifikasi\",\"sections\":[{\"key\":\"aktivitas\",\"label\":\"V. AKTIVITAS DAN TANGGUNG JAWAB\",\"type\":\"repeatable_group\",\"auto_number\":\"5.\",\"min_groups\":1,\"add_button_label\":\"+ Tambah Aktivitas\\/Tanggung Jawab\",\"group_fields\":[{\"key\":\"sub_judul\",\"label\":\"Sub Judul\",\"type\":\"text\",\"placeholder\":\"Sub Judul (Contoh: Tahap Persiapan)\"},{\"key\":\"deskripsi\",\"label\":\"Deskripsi Aktivitas\",\"type\":\"textarea\",\"placeholder\":\"Deskripsi aktivitas...\"},{\"key\":\"pic\",\"label\":\"PIC\",\"type\":\"text\",\"placeholder\":\"PIC (Contoh: Tim ICT)\"}]},{\"key\":\"lampiran\",\"label\":\"VI. LAMPIRAN\",\"type\":\"repeatable_group\",\"min_groups\":0,\"add_button_label\":\"+ Tambah Lampiran Baru\",\"group_fields\":[{\"key\":\"judul\",\"label\":\"Judul Lampiran\",\"type\":\"text\",\"placeholder\":\"Judul Lampiran (Contoh: Form Ceklis)\"},{\"key\":\"keterangan\",\"label\":\"Keterangan\",\"type\":\"textarea\",\"placeholder\":\"Keterangan \\/ caption lampiran (opsional)...\"},{\"key\":\"gambar\",\"label\":\"Foto \\/ Gambar (opsional)\",\"type\":\"image\",\"image_accept\":\"image\\/jpeg,image\\/png\",\"image_max_mb\":2}]},{\"key\":\"pembuat_tambahan\",\"label\":\"Pembuat Tambahan (opsional)\",\"type\":\"user_picker\",\"multiple\":true,\"required\":false,\"hint\":\"Gunakan tombol + jika pembuat lebih dari 1 orang.\"},{\"key\":\"peninjau\",\"label\":\"Ditinjau Oleh (DH\\/SH)\",\"type\":\"user_picker\",\"role_filter\":[\"group_leader\",\"section_head\"],\"required\":true},{\"key\":\"penyetuju\",\"label\":\"Disetujui Oleh\",\"type\":\"user_picker\",\"role_filter\":[\"pimpinan\"],\"required\":true}]}],\"approval_page_layout\":{\"columns\":[\"Nama\",\"Jabatan\",\"Tanggal\",\"Pengesahan\"],\"rows\":[{\"role_label\":\"Dibuat Oleh\",\"role\":\"pembuat\"},{\"role_label\":\"Ditinjau Oleh\",\"role\":\"peninjau\"},{\"role_label\":\"Disetujui Oleh\",\"role\":\"penyetuju\"}],\"stamp_on_published\":\"APPROVED\"}}', 'inti', 'all_departments', 1, '2026-07-12 00:37:14', '2026-07-25 04:00:10'),
(2, 'IK', 'Instruksi Kerja', '{\"doc_type\":\"IK\",\"doc_type_label\":\"INSTRUKSI KERJA\",\"header\":\"_kop\",\"footer\":\"_footer\",\"footer_text\":\"Dokumen elektronik ini merupakan dokumen tidak terkendali apabila dicetak.\",\"approval_page\":\"_pengesahan\",\"steps\":[{\"step\":1,\"title\":\"Aktivitas & Pengesahan\",\"sections\":[{\"key\":\"aktivitas\",\"label\":\"I. AKTIVITAS DAN TANGGUNG JAWAB\",\"type\":\"repeatable_group\",\"auto_number\":\"1.\",\"min_groups\":1,\"add_button_label\":\"+ Tambah Aktivitas\\/Tanggung Jawab\",\"group_fields\":[{\"key\":\"sub_judul\",\"label\":\"Sub Judul\",\"type\":\"text\",\"placeholder\":\"Sub Judul (Contoh: Pemeliharaan bulanan)\"},{\"key\":\"deskripsi\",\"label\":\"Deskripsi Aktivitas\",\"type\":\"textarea\",\"placeholder\":\"Deskripsi aktivitas...\"},{\"key\":\"pic\",\"label\":\"PIC\",\"type\":\"text\",\"placeholder\":\"PIC (Contoh: ICT)\"}]},{\"key\":\"pembuat_tambahan\",\"label\":\"Pembuat Tambahan (opsional)\",\"type\":\"user_picker\",\"multiple\":true,\"required\":false,\"hint\":\"Gunakan tombol + jika pembuat lebih dari 1 orang.\"},{\"key\":\"peninjau_penyetuju\",\"label\":\"Ditinjau & Disetujui Oleh (SH\\/DH Dept)\",\"type\":\"user_picker\",\"role_filter\":[\"section_head\",\"departemen_head\"],\"required\":true}]}],\"approval_page_layout\":{\"columns\":[\"Nama\",\"Jabatan\",\"Tanggal\",\"Pengesahan\"],\"rows\":[{\"role_label\":\"Dibuat Oleh\",\"role\":\"pembuat\"},{\"role_label\":\"Ditinjau dan Disetujui Oleh\",\"role\":\"peninjau_penyetuju\"}],\"stamp_on_published\":\"APPROVED\"}}', 'inti', 'all_departments', 1, '2026-07-12 06:36:16', '2026-07-23 07:48:05'),
(3, 'SP', 'Standar Produksi', '{\"doc_type\":\"SP\",\"doc_type_label\":\"STANDARD PRODUKSI\",\"header\":\"_kop\",\"footer\":\"_footer\",\"footer_text\":\"Dokumen elektronik ini merupakan dokumen tidak terkendali apabila dicetak.\",\"approval_page\":\"_pengesahan\",\"steps\":[{\"step\":1,\"title\":\"Tujuan, Ruang Lingkup, Referensi & Definisi\",\"sections\":[{\"key\":\"tujuan\",\"label\":\"I. TUJUAN\",\"type\":\"rich_list\",\"auto_number\":\"1.\",\"min_items\":1,\"placeholder\":\"Masukkan poin tujuan...\"},{\"key\":\"ruang_lingkup\",\"label\":\"II. RUANG LINGKUP\",\"type\":\"rich_list\",\"auto_number\":\"2.\",\"min_items\":1,\"placeholder\":\"Masukkan poin ruang lingkup...\"},{\"key\":\"referensi\",\"label\":\"III. REFERENSI\",\"type\":\"reference_picker\",\"auto_number\":\"3.\",\"allow_add\":true,\"placeholder\":\"Masukkan referensi...\",\"suggestions\":[\"ISO 9001:2015 Sistem Manajemen Mutu\",\"ISO 45001:2018 Sistem Manajemen K3\",\"ISO 14001:2015 Sistem Manajemen Lingkungan\",\"SMKP Minerba (Permen ESDM No. 26\\/2018)\",\"UU No. 1 Tahun 1970 tentang Keselamatan Kerja\"]},{\"key\":\"definisi\",\"label\":\"IV. DEFINISI\",\"type\":\"rich_list\",\"auto_number\":\"4.\",\"placeholder\":\"Masukkan definisi...\"}]},{\"step\":2,\"title\":\"Aktivitas, Lampiran & Verifikasi\",\"sections\":[{\"key\":\"aktivitas\",\"label\":\"V. AKTIVITAS DAN TANGGUNG JAWAB\",\"type\":\"repeatable_group\",\"auto_number\":\"5.\",\"min_groups\":1,\"add_button_label\":\"+ Tambah Aktivitas\\/Tanggung Jawab\",\"group_fields\":[{\"key\":\"sub_judul\",\"label\":\"Sub Judul\",\"type\":\"text\",\"placeholder\":\"Sub Judul (Contoh: Tahap Persiapan)\"},{\"key\":\"deskripsi\",\"label\":\"Deskripsi Aktivitas\",\"type\":\"textarea\",\"placeholder\":\"Deskripsi aktivitas...\"},{\"key\":\"pic\",\"label\":\"PIC\",\"type\":\"text\",\"placeholder\":\"PIC (Contoh: Tim ICT)\"}]},{\"key\":\"lampiran\",\"label\":\"VI. LAMPIRAN\",\"type\":\"repeatable_group\",\"min_groups\":0,\"add_button_label\":\"+ Tambah Lampiran Baru\",\"group_fields\":[{\"key\":\"judul\",\"label\":\"Judul Lampiran\",\"type\":\"text\",\"placeholder\":\"Judul Lampiran (Contoh: Form Ceklis)\"},{\"key\":\"keterangan\",\"label\":\"Keterangan\",\"type\":\"textarea\",\"placeholder\":\"Keterangan \\/ caption lampiran (opsional)...\"},{\"key\":\"gambar\",\"label\":\"Foto \\/ Gambar (opsional)\",\"type\":\"image\",\"image_accept\":\"image\\/jpeg,image\\/png\",\"image_max_mb\":2}]},{\"key\":\"pembuat_tambahan\",\"label\":\"Pembuat Tambahan (opsional)\",\"type\":\"user_picker\",\"multiple\":true,\"required\":false,\"hint\":\"Gunakan tombol + jika pembuat lebih dari 1 orang.\"},{\"key\":\"peninjau_penyetuju\",\"label\":\"Ditinjau & Disetujui Oleh (SH\\/DH Dept)\",\"type\":\"user_picker\",\"role_filter\":[\"section_head\",\"departemen_head\"],\"required\":true}]}],\"approval_page_layout\":{\"columns\":[\"Nama\",\"Jabatan\",\"Tanggal\",\"Pengesahan\"],\"rows\":[{\"role_label\":\"Dibuat Oleh\",\"role\":\"pembuat\"},{\"role_label\":\"Ditinjau dan Disetujui Oleh\",\"role\":\"peninjau_penyetuju\"}],\"stamp_on_published\":\"APPROVED\"}}', 'inti', 'all_departments', 1, '2026-07-12 06:36:16', '2026-07-23 07:48:05'),
(4, 'JSA', 'Job Safety Analysis', '{\"doc_type\":\"JSA\",\"doc_type_label\":\"FORMULIR JOB SAFETY ANALYSIS\",\"orientation\":\"landscape\",\"header\":\"_kop_jsa\",\"footer\":\"_footer\",\"print_view\":\"documents.print.render-jsa\",\"footer_text\":\"Dokumen elektronik ini merupakan dokumen tidak terkendali apabila dicetak.\",\"approval_page\":\"_pengesahan\",\"steps\":[{\"step\":1,\"title\":\"Informasi Umum\",\"sections\":[{\"key\":\"lokasi_kerja\",\"label\":\"Lokasi Kerja\",\"type\":\"text\",\"placeholder\":\"mis. View Point\"},{\"key\":\"apd\",\"label\":\"APD yang digunakan\",\"type\":\"rich_list\",\"min_items\":1,\"placeholder\":\"mis. Helm safety, Body harness, Sarung tangan...\"},{\"key\":\"tools\",\"label\":\"Peralatan yang digunakan\",\"type\":\"rich_list\",\"min_items\":1,\"placeholder\":\"mis. Obeng, Bor, Tang...\"},{\"key\":\"form_tgl_efektif\",\"label\":\"Tgl. Efektif (kop)\",\"type\":\"date\"},{\"key\":\"peninjau\",\"label\":\"Ditinjau Oleh\",\"type\":\"user_picker\",\"role_filter\":[\"group_leader\",\"section_head\"],\"required\":true},{\"key\":\"penyetuju\",\"label\":\"Disetujui Oleh\",\"type\":\"user_picker\",\"role_filter\":[\"pimpinan\"],\"required\":true}]},{\"step\":2,\"title\":\"Analisa Bahaya\",\"sections\":[{\"key\":\"analisa\",\"label\":\"Analisa Bahaya\",\"type\":\"jsa_analysis\",\"help\":\"Masukkan tahapan pekerjaan, potensi bahaya yang mungkin timbul, dan langkah pengendaliannya.\"}]}],\"approval_page_layout\":{\"columns\":[\"Nama\",\"Jabatan\",\"Tanggal\",\"Pengesahan\"],\"rows\":[{\"role_label\":\"Dibuat Oleh\",\"role\":\"pembuat\"},{\"role_label\":\"Ditinjau Oleh\",\"role\":\"peninjau\"},{\"role_label\":\"Disetujui Oleh\",\"role\":\"penyetuju\"}],\"stamp_on_published\":\"APPROVED\"}}', 'inti', 'all_departments', 1, '2026-07-12 06:36:16', '2026-08-03 23:27:04');

-- --------------------------------------------------------

--
-- Table structure for table `document_versions`
--

CREATE TABLE `document_versions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `document_id` bigint(20) UNSIGNED NOT NULL,
  `no_revisi` int(10) UNSIGNED NOT NULL,
  `snapshot_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`snapshot_json`)),
  `created_by` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `document_versions`
--

INSERT INTO `document_versions` (`id`, `document_id`, `no_revisi`, `snapshot_json`, `created_by`, `created_at`, `updated_at`) VALUES
(265, 2037, 0, '{\"title\":\"JSA TESTING NEW SESSION\",\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"no_revisi\":0,\"status\":\"published\",\"reviewer_id\":3,\"approver_id\":2,\"published_at\":\"2026-07-21 21:30:34\",\"contents\":{\"analisa\":[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan.\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}],\"apd\":[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"],\"form_tgl_efektif\":\"2026-07-22\",\"lokasi_kerja\":null,\"tools\":[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]}}', 5, '2026-07-21 13:35:15', '2026-07-21 13:35:15'),
(275, 2038, 1, '{\"title\":\"JSA TESTING NEW SESSION\",\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"no_revisi\":1,\"status\":\"published\",\"reviewer_id\":3,\"approver_id\":2,\"published_at\":\"2026-07-21 21:51:31\",\"contents\":{\"analisa\":[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan.\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}],\"apd\":[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"],\"catatan_revisi\":[{\"no_rev\":1,\"tanggal\":\"2026-07-21\",\"halaman\":\"1\",\"catatan\":\"Penambahan Lokasi Kerja\"}],\"form_tgl_efektif\":\"2026-07-22\",\"lokasi_kerja\":\"View Point\",\"tools\":[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]}}', 5, '2026-07-23 00:02:12', '2026-07-23 00:02:12'),
(276, 2039, 0, '{\"title\":\"SOP HANDOVER\",\"doc_number\":\"PPA-ADRO-SOP-ICTMD-05\",\"no_revisi\":0,\"status\":\"published\",\"reviewer_id\":3,\"approver_id\":2,\"published_at\":\"2026-07-21 22:43:20\",\"contents\":{\"aktivitas\":[{\"sub_judul\":\"Persiapan Handover\",\"deskripsi\":\"Pemberi handover menyiapkan seluruh aset, dokumen, akun, serta informasi pekerjaan yang akan diserahterimakan dan memastikan seluruh data telah lengkap.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pemeriksaan Kelengkapan\",\"deskripsi\":\"Melakukan pemeriksaan terhadap aset, dokumen, akun, lisensi, maupun pekerjaan yang akan diserahterimakan berdasarkan checklist handover.\",\"pic\":\"Pemberi Handover \\/ Penerima Handover\"},{\"sub_judul\":\"Pelaksanaan Handover\",\"deskripsi\":\"Melaksanakan proses serah terima aset, pekerjaan, dan informasi kepada penerima serta memberikan penjelasan mengenai kondisi dan status pekerjaan.\",\"pic\":\"Pemberi Handover\"},{\"sub_judul\":\"Verifikasi Hasil Handover\",\"deskripsi\":\"Penerima melakukan verifikasi terhadap seluruh aset, dokumen, maupun pekerjaan yang diterima untuk memastikan kesesuaian dengan checklist handover.\",\"pic\":\"Penerima Handover\"},{\"sub_judul\":\"Dokumentasi dan Persetujuan\",\"deskripsi\":\"Mengisi Berita Acara Serah Terima (BAST), memperoleh tanda tangan pihak terkait, serta mengarsipkan dokumen handover sebagai bukti administrasi.\",\"pic\":\"Admin ICT \\/ Document Control\"},{\"sub_judul\":\"Penutupan Proses Handover\",\"deskripsi\":\"Melakukan pembaruan data inventaris, penyesuaian hak akses apabila diperlukan, serta menyatakan proses handover telah selesai.\",\"pic\":\"ICT Administrator\"}],\"definisi\":[\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Pemberi Handover adalah personel yang menyerahkan aset, dokumen, pekerjaan, atau tanggung jawab kepada pihak lain.\",\"Penerima Handover adalah personel yang menerima aset, dokumen, pekerjaan, atau tanggung jawab serta bertanggung jawab atas pengelolaannya setelah proses serah terima selesai.\",\"Checklist Handover adalah daftar pemeriksaan yang digunakan untuk memastikan seluruh item yang diserahterimakan telah lengkap dan sesuai.\",\"Berita Acara Serah Terima (BAST) adalah dokumen resmi yang menjadi bukti telah dilaksanakannya proses handover antara kedua belah pihak.\"],\"lampiran\":[{\"judul\":\"Form Checklist Handover\",\"keterangan\":\"Daftar pemeriksaan yang digunakan untuk memastikan seluruh aset, dokumen, akun, dan pekerjaan telah diserahterimakan secara lengkap.\",\"gambar\":null},{\"judul\":\"Berita Acara Serah Terima (BAST)\",\"keterangan\":\"Dokumen resmi yang berisi informasi proses handover serta ditandatangani oleh pemberi, penerima, dan pihak yang berwenang sebagai bukti serah terima.\",\"gambar\":null},{\"judul\":\"Daftar Inventaris Aset\",\"keterangan\":\"Daftar aset yang diserahterimakan, meliputi nama aset, nomor inventaris, kondisi aset, dan keterangan lainnya.\",\"gambar\":null},{\"judul\":\"Dokumentasi Foto Handover\",\"keterangan\":\"Dokumentasi berupa foto yang menunjukkan proses serah terima aset atau pekerjaan sebagai bukti pelaksanaan handover.\",\"gambar\":null}],\"referensi\":[\"Kebijakan Pengelolaan Aset Teknologi Informasi PT PPA\",\"Standar Operasional Departemen ICT mengenai Manajemen Aset IT.\",\"Peraturan Perusahaan terkait Pengelolaan Dokumen dan Serah Terima Aset.\",\"ISO 9001:2015 \\u2013 Quality Management System.\",\"ISO\\/IEC 27001 \\u2013 Information Security Management System.\"],\"ruang_lingkup\":[\"SOP ini berlaku untuk seluruh proses handover perangkat IT, dokumen, akun sistem, dan pekerjaan yang dikelola oleh Departemen ICT.\",\"SOP ini diterapkan pada kegiatan serah terima antar personel, antar shift, maupun pada saat mutasi, cuti panjang, resign, atau pergantian PIC.\",\"SOP ini mencakup proses persiapan, pemeriksaan, verifikasi, dokumentasi, hingga persetujuan handover.\",\"SOP ini berlaku bagi seluruh karyawan, kontraktor, maupun pihak ketiga yang terlibat dalam proses handover.\"],\"tujuan\":[\"Menetapkan tata cara pelaksanaan proses handover perangkat, pekerjaan, maupun dokumen agar berjalan tertib, terdokumentasi, dan dapat dipertanggungjawabkan.\",\"Memastikan seluruh aset, informasi, dan tanggung jawab telah diserahkan secara lengkap kepada pihak penerima.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\",\"Menjamin adanya bukti administrasi atas setiap proses handover yang dilakukan.\"]}}', 5, '2026-07-23 00:02:15', '2026-07-23 00:02:15'),
(403, 2182, 2, '{\"title\":\"JSA TESTING NEW SESSION\",\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"no_revisi\":2,\"status\":\"published\",\"reviewer_id\":3,\"approver_id\":2,\"published_at\":\"2026-07-24 16:30:30\",\"contents\":{\"analisa\":[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan dan pastikan mengganti peralatan yang rusak atau tidak layak pakai, sehingga akan di gunakan peralatan yang sesuai fungsi dan spesifikasinya\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}],\"apd\":[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"],\"catatan_revisi\":[{\"no_rev\":1,\"tanggal\":\"2026-07-21\",\"halaman\":\"1\",\"catatan\":\"Penambahan Lokasi Kerja\"},{\"no_rev\":2,\"tanggal\":\"2026-07-23\",\"halaman\":\"2\",\"catatan\":\"Perubahan standar prosedur kerja\"}],\"form_tgl_efektif\":\"2026-07-22\",\"jsa_checklist\":{\"L0-B0-P0\":\"check\",\"L0-B0-P1\":\"check\",\"L0-B0-P2\":\"check\",\"L0-B1-P0\":\"check\",\"L0-B1-P1\":\"check\",\"L0-B1-P2\":\"check\",\"L0-B2-P0\":\"check\",\"L1-B0-P0\":\"check\",\"L1-B0-P1\":\"check\",\"L1-B0-P2\":\"check\",\"L1-B1-P0\":\"check\",\"L1-B1-P1\":\"check\",\"L1-B1-P2\":\"check\",\"L1-B2-P0\":\"check\",\"L2-B0-P0\":\"check\",\"L2-B0-P1\":\"check\",\"L2-B0-P2\":\"check\",\"L2-B1-P0\":\"check\",\"L2-B2-P0\":\"check\",\"L2-B2-P1\":\"check\",\"L2-B2-P2\":\"check\",\"L3-B0-P0\":\"check\",\"L3-B0-P1\":\"check\",\"L3-B0-P2\":\"check\",\"L3-B0-P3\":\"check\",\"L3-B1-P0\":\"check\",\"L3-B1-P1\":\"check\",\"L3-B1-P2\":\"check\",\"L3-B1-P3\":\"check\"},\"lokasi_kerja\":\"View Point\",\"tools\":[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]}}', 5, '2026-07-25 03:19:39', '2026-07-25 03:19:39'),
(480, 2183, 1, '{\"title\":\"SOP HANDOVER\",\"doc_number\":\"PPA-ADRO-SOP-ICTMD-05\",\"no_revisi\":1,\"status\":\"published\",\"reviewer_id\":3,\"approver_id\":2,\"published_at\":\"2026-07-25 09:08:16\",\"contents\":{\"aktivitas\":[{\"sub_judul\":\"Persiapan Handover\",\"deskripsi\":\"Pemberi handover menyiapkan seluruh aset, dokumen, akun, serta informasi pekerjaan yang akan diserahterimakan dan memastikan seluruh data telah lengkap.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pemeriksaan Kelengkapan\",\"deskripsi\":\"Melakukan pemeriksaan terhadap aset, dokumen, akun, lisensi, maupun pekerjaan yang akan diserahterimakan berdasarkan checklist handover.\",\"pic\":\"Pemberi Handover \\/ Penerima Handover\"},{\"sub_judul\":\"Pelaksanaan Handover\",\"deskripsi\":\"Melaksanakan proses serah terima aset, pekerjaan, dan informasi kepada penerima serta memberikan penjelasan mengenai kondisi dan status pekerjaan.\",\"pic\":\"Pemberi Handover\"},{\"sub_judul\":\"Verifikasi Hasil Handover\",\"deskripsi\":\"Penerima melakukan verifikasi terhadap seluruh aset, dokumen, maupun pekerjaan yang diterima untuk memastikan kesesuaian dengan checklist handover.\",\"pic\":\"Penerima Handover\"},{\"sub_judul\":\"Dokumentasi dan Persetujuan\",\"deskripsi\":\"Mengisi Berita Acara Serah Terima (BAST), memperoleh tanda tangan pihak terkait, serta mengarsipkan dokumen handover sebagai bukti administrasi.\",\"pic\":\"Admin ICT \\/ Document Control\"},{\"sub_judul\":\"Penutupan Proses Handover\",\"deskripsi\":\"Melakukan pembaruan data inventaris, penyesuaian hak akses apabila diperlukan, serta menyatakan proses handover telah selesai.\",\"pic\":\"ICT Administrator\"}],\"catatan_revisi\":[{\"no_rev\":1,\"tanggal\":\"2026-07-23\",\"halaman\":\"3\",\"catatan\":\"Penambahan foto pada lampiran\"}],\"definisi\":[\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Pemberi Handover adalah personel yang menyerahkan aset, dokumen, pekerjaan, atau tanggung jawab kepada pihak lain.\",\"Penerima Handover adalah personel yang menerima aset, dokumen, pekerjaan, atau tanggung jawab serta bertanggung jawab atas pengelolaannya setelah proses serah terima selesai.\",\"Checklist Handover adalah daftar pemeriksaan yang digunakan untuk memastikan seluruh item yang diserahterimakan telah lengkap dan sesuai.\",\"Berita Acara Serah Terima (BAST) adalah dokumen resmi yang menjadi bukti telah dilaksanakannya proses handover antara kedua belah pihak.\"],\"jsa_checklist\":[],\"lampiran\":[{\"judul\":\"Form Checklist Handover\",\"keterangan\":\"Daftar pemeriksaan yang digunakan untuk memastikan seluruh aset, dokumen, akun, dan pekerjaan telah diserahterimakan secara lengkap.\",\"gambar\":\"lampiran\\/ICTMD\\/SOP\\/img_6a615a5f085e0.png\"},{\"judul\":\"Berita Acara Serah Terima (BAST)\",\"keterangan\":\"Dokumen resmi yang berisi informasi proses handover serta ditandatangani oleh pemberi, penerima, dan pihak yang berwenang sebagai bukti serah terima.\",\"gambar\":null},{\"judul\":\"Daftar Inventaris Aset\",\"keterangan\":\"Daftar aset yang diserahterimakan, meliputi nama aset, nomor inventaris, kondisi aset, dan keterangan lainnya.\",\"gambar\":null},{\"judul\":\"Dokumentasi Foto Handover\",\"keterangan\":\"Dokumentasi berupa foto yang menunjukkan proses serah terima aset atau pekerjaan sebagai bukti pelaksanaan handover.\",\"gambar\":null}],\"referensi\":[\"Kebijakan Pengelolaan Aset Teknologi Informasi PT PPA\",\"Standar Operasional Departemen ICT mengenai Manajemen Aset IT.\",\"Peraturan Perusahaan terkait Pengelolaan Dokumen dan Serah Terima Aset.\",\"ISO 9001:2015 \\u2013 Quality Management System.\",\"ISO\\/IEC 27001 \\u2013 Information Security Management System.\"],\"ruang_lingkup\":[\"SOP ini berlaku untuk seluruh proses handover perangkat IT, dokumen, akun sistem, dan pekerjaan yang dikelola oleh Departemen ICT.\",\"SOP ini diterapkan pada kegiatan serah terima antar personel, antar shift, maupun pada saat mutasi, cuti panjang, resign, atau pergantian PIC.\",\"SOP ini mencakup proses persiapan, pemeriksaan, verifikasi, dokumentasi, hingga persetujuan handover.\",\"SOP ini berlaku bagi seluruh karyawan, kontraktor, maupun pihak ketiga yang terlibat dalam proses handover.\"],\"tujuan\":[\"Menetapkan tata cara pelaksanaan proses handover perangkat, pekerjaan, maupun dokumen agar berjalan tertib, terdokumentasi, dan dapat dipertanggungjawabkan.\",\"Memastikan seluruh aset, informasi, dan tanggung jawab telah diserahkan secara lengkap kepada pihak penerima.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\",\"Menjamin adanya bukti administrasi atas setiap proses handover yang dilakukan.\"]}}', 5, '2026-07-28 02:34:02', '2026-07-28 02:34:02'),
(571, 4383, 0, '{\"title\":\"Penggunaan Radio\",\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"no_revisi\":0,\"status\":\"published\",\"reviewer_id\":3,\"approver_id\":2,\"published_at\":\"2026-08-01 10:41:49\",\"contents\":{\"aktivitas\":[{\"sub_judul\":\"Pemeriksaan Kondisi Radio\",\"deskripsi\":\"Memeriksa kondisi fisik radio HT, antena, baterai, dan tombol PTT untuk memastikan perangkat dalam kondisi baik sebelum digunakan.\",\"pic\":\"Pengguna Radio HT\"},{\"sub_judul\":\"Pemeriksaan Channel\",\"deskripsi\":\"Memastikan radio berada pada channel yang sesuai serta melakukan radio check untuk memastikan komunikasi berjalan dengan baik.\",\"pic\":\"Pengguna Radio HT\"},{\"sub_judul\":\"Penanganan Gangguan Komunikasi\",\"deskripsi\":\"Melakukan pemeriksaan awal apabila radio mengalami gangguan serta melaporkan kepada ICT MD apabila ditemukan kerusakan atau radio tidak berfungsi normal.\",\"pic\":\"Pengguna Radio HT \\/ ICT MD\"},{\"sub_judul\":\"Pemeriksaan dan Perbaikan Radio\",\"deskripsi\":\"Melakukan diagnosis, perbaikan, penggantian perangkat, atau konfigurasi radio HT apabila terdapat laporan kerusakan dari pengguna.\",\"pic\":\"ICT MD\"},{\"sub_judul\":\"Penyimpanan dan Pemeliharaan Radio HT\",\"deskripsi\":\"Melakukan pembersihan, pengisian daya baterai, penyimpanan radio HT, serta inspeksi berkala untuk memastikan perangkat selalu siap digunakan.\",\"pic\":\"ICT MD\"}],\"definisi\":[\"Handy Talky (HT) adalah perangkat komunikasi radio dua arah yang digunakan untuk mendukung komunikasi suara secara langsung antar pengguna melalui frekuensi radio pada area operasional.\",\"Channel adalah frekuensi komunikasi yang telah ditentukan untuk digunakan oleh pengguna radio HT sesuai dengan kebutuhan operasional, sehingga komunikasi dapat berlangsung secara tertib dan tidak saling mengganggu.\",\"Push To Talk (PTT) adalah tombol pada radio HT yang digunakan untuk mengaktifkan transmisi suara. Pengguna harus menekan tombol PTT saat berbicara dan melepaskannya setelah selesai agar pengguna lain dapat melakukan komunikasi.\",\"Call Sign adalah identitas atau kode panggilan yang digunakan oleh setiap pengguna atau unit kerja saat berkomunikasi melalui radio HT untuk memudahkan identifikasi dan menghindari kesalahan penyampaian informasi.\"],\"lampiran\":[{\"judul\":\"Form Checklist Kondisi Radio HT\",\"keterangan\":\"Form yang digunakan untuk mencatat hasil pemeriksaan kondisi radio HT sebelum dan sesudah digunakan.\",\"gambar\":null},{\"judul\":\"Panduan Etika Komunikasi Radio HT\",\"keterangan\":\"Berisi tata cara berkomunikasi menggunakan radio HT, termasuk penggunaan call sign, prosedur pemanggilan, dan etika komunikasi.\",\"gambar\":null},{\"judul\":\"Daftar Channel Radio HT\",\"keterangan\":\"Dokumen yang memuat pembagian channel radio HT beserta fungsi atau area operasional masing-masing channel.\",\"gambar\":null}],\"referensi\":[\"Undang-Undang Republik Indonesia Nomor 1 Tahun 1970 tentang Keselamatan Kerja\",\"Peraturan Menteri Ketenagakerjaan Republik Indonesia yang mengatur Keselamatan dan Kesehatan Kerja (K3).\",\"Manual Book\\/Operation Manual Handy Talky sesuai tipe atau merek yang digunakan.\",\"Standar Operasional Prosedur (SOP) Komunikasi Operasional dan Keselamatan Kerja Perusahaan.\"],\"ruang_lingkup\":[\"Pemeriksaan kondisi radio HT sebelum digunakan.\",\"Penggunaan radio HT untuk komunikasi operasional selama kegiatan kerja.\",\"Penanganan gangguan atau kerusakan radio HT selama penggunaan.\",\"Penyimpanan, pengisian daya, dan perawatan radio HT setelah selesai digunakan.\"],\"tujuan\":[\"Menjadi pedoman penggunaan radio HT agar komunikasi operasional berlangsung secara efektif, jelas, dan tepat sasaran.\",\"Meminimalkan kesalahan komunikasi yang dapat memengaruhi keselamatan kerja dan kelancaran operasional.\",\"Menjaga kondisi radio HT agar selalu siap digunakan melalui penggunaan dan penyimpanan yang benar.\",\"Meningkatkan disiplin dan kepatuhan seluruh pengguna terhadap prosedur komunikasi yang berlaku di perusahaan.\"]}}', 5, '2026-08-01 02:44:22', '2026-08-01 02:44:22'),
(582, 3952, 0, '{\"title\":\"Testing Dokumen SOP\",\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"no_revisi\":0,\"status\":\"published\",\"reviewer_id\":3,\"approver_id\":2,\"published_at\":\"2026-08-01 10:53:25\",\"contents\":{\"aktivitas\":[{\"sub_judul\":\"Persiapan Handover\",\"deskripsi\":\"Pemberi handover menyiapkan seluruh aset, dokumen, akun, serta informasi\\r\\npekerjaan yang akan diserahterimakan dan memastikan seluruh data telah\\r\\nlengkap.\",\"pic\":\"ICT\"},{\"sub_judul\":\"Pemeriksaan Kelengkapan\",\"deskripsi\":\"Melakukan pemeriksaan terhadap aset, dokumen, akun, lisensi, maupun\\r\\npekerjaan yang akan diserahterimakan berdasarkan checklist handover.\",\"pic\":\"Pemberi\\/Penerima Handover\"},{\"sub_judul\":\"Pelaksanaan Handover\",\"deskripsi\":\"Melaksanakan proses serah terima aset, pekerjaan, dan informasi kepada\\r\\npenerima serta memberikan penjelasan mengenai kondisi dan status\\r\\npekerjaan\",\"pic\":\"Pemberi Handover\"},{\"sub_judul\":\"Verifikasi Hasil Handover\",\"deskripsi\":\"Penerima melakukan verifikasi terhadap seluruh aset, dokumen, maupun\\r\\npekerjaan yang diterima untuk memastikan kesesuaian dengan checklist\\r\\nhandover\",\"pic\":\"Penerima Handover\"},{\"sub_judul\":\"Dokumentasi dan Persetujuan\",\"deskripsi\":\"Mengisi Berita Acara Serah Terima (BAST), memperoleh tanda tangan pihak\\r\\nterkait, serta mengarsipkan dokumen handover sebagai bukti administrasi\",\"pic\":\"ICT\"},{\"sub_judul\":\"Penutupan Proses\",\"deskripsi\":\"Melakukan pembaruan data inventaris, penyesuaian hak akses apabila diperlukan, serta menyatakan proses handover telah selesaI\",\"pic\":\"ICT\"}],\"definisi\":[\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Handover adalah proses serah terima aset, dokumen, pekerjaan, atau tanggung jawab dari pihak pemberi kepada pihak penerima yang dibuktikan melalui dokumen resmi.\",\"Penerima Handover adalah personel yang menerima aset, dokumen, pekerjaan, atau tanggung jawab serta bertanggung jawab atas pengelolaannya setelah proses serah terima selesai.\",\"Checklist Handover adalah daftar pemeriksaan yang digunakan untuk memastikan seluruh item yang diserahterimakan telah lengkap dan sesuai.\",\"Berita Acara Serah Terima (BAST) adalah dokumen resmi yang menjadi bukti telah dilaksanakannya proses handover antara kedua belah pihak\"],\"lampiran\":[{\"judul\":\"Form Checklist\",\"keterangan\":\"Daftar pemeriksaan yang digunakan untuk memastikan seluruh aset, dokumen, akun, dan pekerjaan\\r\\ntelah diserahterimakan secara lengkap.\",\"gambar\":null},{\"judul\":\"Berita Acara Serah Terima\",\"keterangan\":\"Dokumen resmi yang berisi informasi proses handover serta ditandatangani oleh pemberi, penerima, dan pihak yang berwenang sebagai bukti serah terima.\",\"gambar\":null},{\"judul\":\"Testing Foto\",\"keterangan\":\"LOGO SMARTPRO\",\"gambar\":\"lampiran\\/ICTMD\\/SOP\\/img_6a67f9a2bebf6.png\"}],\"referensi\":[\"Kebijakan Pengelolaan Aset Teknologi Informasi PT PPA\",\"Standar Operasional Departemen ICT mengenai Manajemen Aset IT.\",\"Peraturan Perusahaan terkait Pengelolaan Dokumen dan Serah Terima Aset.\",\"ISO 9001:2015 \\u2013 Quality Management System.\",\"ISO\\/IEC 27001 \\u2013 Information Security Management System.\"],\"ruang_lingkup\":[\"SOP ini berlaku untuk seluruh proses handover perangkat IT, dokumen, akun sistem, dan pekerjaan yang dikelola oleh Departemen ICT.\",\"SOP ini diterapkan pada kegiatan serah terima antar personel, antar shift, maupun pada saat mutasi, cuti panjang, resign, atau pergantian PIC.\",\"SOP ini mencakup proses persiapan, pemeriksaan, verifikasi, dokumentasi, hingga persetujuan handover.\",\"SOP ini berlaku bagi seluruh karyawan, kontraktor, maupun pihak ketiga yang terlibat dalam proses handover\"],\"tujuan\":[\"Menetapkan tata cara pelaksanaan proses handover perangkat, pekerjaan, maupun dokumen agar berjalan tertib, terdokumentasi, dan dapat dipertanggungjawabkan.\",\"Memastikan seluruh aset, informasi, dan tanggung jawab telah diserahkan secara lengkap kepada pihak penerima.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\",\"Mencegah terjadinya kehilangan aset, informasi, maupun kesalahan operasional akibat proses serah terima yang tidak terdokumentasi.\"]}}', 5, '2026-08-01 06:09:24', '2026-08-01 06:09:24'),
(1007, 3233, 3, '{\"title\":\"JSA TESTING NEW SESSION\",\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"no_revisi\":3,\"status\":\"published\",\"reviewer_id\":22,\"approver_id\":22,\"published_at\":\"2026-07-25 12:15:23\",\"contents\":{\"analisa\":[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan dan pastikan mengganti peralatan yang rusak atau tidak layak pakai, sehingga akan di gunakan peralatan yang sesuai fungsi dan spesifikasinya\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}],\"apd\":[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"],\"catatan_revisi\":[{\"no_rev\":1,\"tanggal\":\"2026-07-21\",\"halaman\":\"1\",\"catatan\":\"Penambahan Lokasi Kerja\"},{\"no_rev\":2,\"tanggal\":\"2026-07-23\",\"halaman\":\"2\",\"catatan\":\"Perubahan standar prosedur kerja\"},{\"no_rev\":3,\"tanggal\":\"2026-07-25\",\"halaman\":\"2\",\"catatan\":\"pergantian peninjau & pengesahan\"}],\"form_tgl_efektif\":\"2026-07-22\",\"jsa_checklist\":{\"L0-B0-P0\":\"check\",\"L0-B0-P1\":\"check\",\"L0-B0-P2\":\"check\",\"L0-B1-P0\":\"check\",\"L0-B1-P1\":\"check\",\"L0-B1-P2\":\"check\",\"L0-B2-P0\":\"check\",\"L1-B0-P0\":\"check\",\"L1-B0-P1\":\"check\",\"L1-B0-P2\":\"check\",\"L1-B1-P0\":\"check\",\"L1-B1-P1\":\"check\",\"L1-B1-P2\":\"check\",\"L1-B2-P0\":\"check\",\"L2-B0-P0\":\"check\",\"L2-B0-P1\":\"check\",\"L2-B0-P2\":\"check\",\"L2-B1-P0\":\"check\",\"L2-B2-P0\":\"check\",\"L2-B2-P1\":\"check\",\"L2-B2-P2\":\"check\",\"L3-B0-P0\":\"check\",\"L3-B0-P1\":\"check\",\"L3-B0-P2\":\"check\",\"L3-B0-P3\":\"check\",\"L3-B1-P0\":\"check\",\"L3-B1-P1\":\"check\",\"L3-B1-P2\":\"check\",\"L3-B1-P3\":\"check\"},\"lokasi_kerja\":\"View Point\",\"tools\":[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]}}', 5, '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(1041, 8536, 4, '{\"title\":\"JSA TESTING NEW SESSION\",\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"no_revisi\":4,\"status\":\"published\",\"reviewer_id\":679,\"approver_id\":3,\"published_at\":\"2026-08-04 09:34:29\",\"contents\":{\"analisa\":[{\"langkah\":\"Persiapan pekerjaan dengan melakukan pengecekan area kerja, memastikan izin kerja telah diperoleh, serta menyiapkan APD dan peralatan yang diperlukan.\",\"bahaya\":[{\"risiko\":\"Area kerja licin atau tidak rapi sehingga berpotensi menyebabkan terpeleset atau tersandung.\",\"pengendalian\":[\"Pastikan area kerja bersih dan bebas hambatan.\",\"Bersihkan tumpahan air atau oli sebelum pekerjaan dimulai.\",\"Pasang rambu peringatan apabila terdapat potensi bahaya.\"]},{\"risiko\":\"Peralatan kerja tidak lengkap atau rusak sehingga menghambat pekerjaan.\",\"pengendalian\":[\"Periksa kelengkapan peralatan sebelum memulai pekerjaan dan pastikan mengganti peralatan yang rusak atau tidak layak pakai, sehingga akan di gunakan peralatan yang sesuai fungsi dan spesifikasinya\",\"Ganti peralatan yang rusak atau tidak layak pakai.\",\"Gunakan peralatan sesuai fungsi dan spesifikasinya.\"]},{\"risiko\":\"Tidak menggunakan APD yang sesuai.\",\"pengendalian\":[\"Gunakan APD sesuai ketentuan perusahaan.\"]}]},{\"langkah\":\"Melakukan pemeriksaan fisik perangkat komputer, laptop, printer, dan perangkat jaringan untuk memastikan kondisi perangkat dalam keadaan baik.\",\"bahaya\":[{\"risiko\":\"Sengatan listrik akibat perangkat masih terhubung ke sumber listrik.\",\"pengendalian\":[\"Matikan perangkat dan cabut sumber listrik sebelum pemeriksaan.\",\"Pastikan tangan dalam kondisi kering.\",\"Gunakan alat yang memiliki isolasi listrik.\"]},{\"risiko\":\"Terjepit atau tergores komponen perangkat.\",\"pengendalian\":[\"Gunakan alat kerja sesuai fungsi.\",\"Ikuti prosedur pembongkaran perangkat.\",\"Hindari menyentuh komponen sensitif secara langsung.\"]},{\"risiko\":\"Kerusakan perangkat akibat penanganan yang kurang tepat.\",\"pengendalian\":[\"Tangani perangkat dengan hati-hati sesuai prosedur.\"]}]},{\"langkah\":\"Melakukan pembersihan perangkat, update sistem operasi, aplikasi, antivirus, serta pemeriksaan performa perangkat.\",\"bahaya\":[{\"risiko\":\"Debu masuk ke saluran pernapasan.\",\"pengendalian\":[\"Gunakan masker saat membersihkan perangkat.\",\"Gunakan blower dengan tekanan yang sesuai.\",\"Bersihkan perangkat di area yang memiliki ventilasi baik.\"]},{\"risiko\":\"Kesalahan konfigurasi saat proses update.\",\"pengendalian\":[\"Lakukan backup data sebelum update.\"]},{\"risiko\":\"Kehilangan data akibat kegagalan pembaruan.\",\"pengendalian\":[\"Ikuti prosedur pembaruan sesuai standar ICT.\",\"Pastikan kapasitas penyimpanan mencukupi.\",\"Jangan mematikan perangkat selama proses update berlangsung.\"]}]},{\"langkah\":\"Melakukan pengujian perangkat, dokumentasi hasil pekerjaan, dan merapikan area kerja.\",\"bahaya\":[{\"risiko\":\"Perangkat tidak berfungsi setelah pemeliharaan.\",\"pengendalian\":[\"Lakukan functional test sebelum perangkat digunakan.\",\"Periksa kembali konfigurasi sistem.\",\"Pastikan seluruh kabel telah terpasang dengan benar.\",\"Dokumentasikan hasil pengujian.\"]},{\"risiko\":\"Area kerja tidak rapi sehingga membahayakan pengguna lain.\",\"pengendalian\":[\"Rapikan seluruh peralatan setelah pekerjaan selesai.\",\"Buang sampah pada tempatnya.\",\"Pastikan tidak ada kabel atau alat yang tertinggal di area kerja.\",\"Lakukan pemeriksaan akhir sebelum meninggalkan lokasi.\"]}]}],\"apd\":[\"Safety Helmet\",\"Safety Shoes\",\"Safety Glasses\",\"Sarung Tangan Kerja\",\"Rompi Safety\"],\"catatan_revisi\":[{\"no_rev\":1,\"tanggal\":\"2026-07-21\",\"halaman\":\"1\",\"catatan\":\"Penambahan Lokasi Kerja\"},{\"no_rev\":2,\"tanggal\":\"2026-07-23\",\"halaman\":\"2\",\"catatan\":\"Perubahan standar prosedur kerja\"},{\"no_rev\":3,\"tanggal\":\"2026-07-25\",\"halaman\":\"2\",\"catatan\":\"pergantian peninjau & pengesahan\"}],\"form_tgl_efektif\":\"2026-07-22\",\"jsa_checklist\":{\"L0-B0-P0\":\"check\",\"L0-B0-P1\":\"check\",\"L0-B0-P2\":\"check\",\"L0-B1-P0\":\"check\",\"L0-B1-P1\":\"check\",\"L0-B1-P2\":\"check\",\"L0-B2-P0\":\"check\",\"L1-B0-P0\":\"check\",\"L1-B0-P1\":\"check\",\"L1-B0-P2\":\"check\",\"L1-B1-P0\":\"check\",\"L1-B1-P1\":\"check\",\"L1-B1-P2\":\"check\",\"L1-B2-P0\":\"check\",\"L2-B0-P0\":\"check\",\"L2-B0-P1\":\"check\",\"L2-B0-P2\":\"check\",\"L2-B1-P0\":\"check\",\"L2-B2-P0\":\"check\",\"L2-B2-P1\":\"check\",\"L2-B2-P2\":\"check\",\"L3-B0-P0\":\"check\",\"L3-B0-P1\":\"check\",\"L3-B0-P2\":\"check\",\"L3-B0-P3\":\"check\",\"L3-B1-P0\":\"check\",\"L3-B1-P1\":\"check\",\"L3-B1-P2\":\"check\",\"L3-B1-P3\":\"check\"},\"lokasi_kerja\":\"View Point\",\"tools\":[\"Obeng\",\"Tang\",\"Multimeter\",\"Kuah Pembersih\",\"Blower Elektrik\",\"Kabel LAN Tester\",\"Crimping Tool\"]}}', 5, '2026-08-04 01:49:24', '2026-08-04 01:49:24');

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_07_12_082503_create_permission_tables', 1),
(5, '2026_07_12_090001_create_departments_table', 1),
(6, '2026_07_12_090002_create_document_types_table', 1),
(7, '2026_07_12_090003_create_documents_table', 1),
(8, '2026_07_12_090004_create_document_contents_table', 1),
(9, '2026_07_12_090005_create_document_versions_table', 1),
(10, '2026_07_12_090006_create_reviews_table', 1),
(11, '2026_07_12_090007_create_approvals_table', 1),
(12, '2026_07_12_090008_create_attachments_table', 1),
(13, '2026_07_12_090009_create_audit_logs_table', 1),
(14, '2026_07_12_090010_create_notifications_table', 1),
(15, '2026_07_12_110000_create_document_authors_table', 1),
(16, '2026_07_13_100001_create_attachment_comments_table', 1),
(17, '2026_07_31_161340_create_personal_access_tokens_table', 2),
(18, '2026_08_01_090000_create_document_feedback_table', 3),
(19, '2026_08_01_093000_add_pending_md_status_to_documents', 3),
(20, '2026_08_01_094000_add_ai_review_enabled_to_users', 3),
(21, '2026_08_03_090000_rename_pending_md_to_verifikasi_md', 4),
(22, '2026_08_03_100000_create_user_off_days_table', 5),
(23, '2026_08_04_100000_add_verdict_to_review_annotations', 6);

-- --------------------------------------------------------

--
-- Table structure for table `model_has_permissions`
--

CREATE TABLE `model_has_permissions` (
  `permission_id` bigint(20) UNSIGNED NOT NULL,
  `model_type` varchar(255) NOT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `model_has_roles`
--

CREATE TABLE `model_has_roles` (
  `role_id` bigint(20) UNSIGNED NOT NULL,
  `model_type` varchar(255) NOT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `model_has_roles`
--

INSERT INTO `model_has_roles` (`role_id`, `model_type`, `model_id`) VALUES
(1, 'App\\Models\\User', 1),
(2, 'App\\Models\\User', 2),
(3, 'App\\Models\\User', 3),
(3, 'App\\Models\\User', 22),
(4, 'App\\Models\\User', 5),
(4, 'App\\Models\\User', 474),
(4, 'App\\Models\\User', 679),
(6, 'App\\Models\\User', 6),
(6, 'App\\Models\\User', 892),
(7, 'App\\Models\\User', 4),
(8, 'App\\Models\\User', 1294);

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` char(36) NOT NULL,
  `type` varchar(255) NOT NULL,
  `notifiable_type` varchar(255) NOT NULL,
  `notifiable_id` bigint(20) UNSIGNED NOT NULL,
  `data` text NOT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `type`, `notifiable_type`, `notifiable_id`, `data`, `read_at`, `created_at`, `updated_at`) VALUES
('0017a5eb-7245-424c-9e13-b7fe8263c8b3', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 1294, '{\"document_id\":5941,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-07\",\"title\":\"acikodms\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-07 perlu ditinjau Management Development.\",\"icon\":\"bi-spellcheck\",\"route\":\"review.md\"}', NULL, '2026-08-03 03:14:47', '2026-08-03 03:14:47'),
('0523a0d7-f141-4a0e-bf6d-5affe15f0cd0', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 1294, '{\"document_id\":5247,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-06\",\"title\":\"TEST MD\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-06 perlu ditinjau Management Development.\",\"icon\":\"bi-spellcheck\",\"route\":\"review.md\"}', NULL, '2026-08-03 01:13:17', '2026-08-03 01:13:17'),
('15732666-49ec-47dd-b8cd-1dba512fe3ab', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 2, '{\"document_id\":4383,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-01 perlu disetujui.\",\"icon\":\"bi-patch-check\",\"route\":\"approvals.index\"}', NULL, '2026-07-31 04:04:21', '2026-07-31 04:04:21'),
('167e5748-94c0-4dea-8d31-40f98b373c60', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":8910,\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"title\":\"JSA TESTING NEW SESSION\",\"message\":\"Dokumen PPA-ADRO-JSA-ICTMD-06 perlu disetujui.\",\"icon\":\"bi-patch-check\",\"route\":\"approvals.index\"}', NULL, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
('357ede23-5779-4cf3-8c8f-73d91419aac5', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":4815,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"title\":\"Testing Dokumen SOP\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-10 disetujui dan kini Berlaku.\",\"icon\":\"bi-check-circle\",\"route\":\"documents.index\"}', NULL, '2026-08-01 06:15:07', '2026-08-01 06:15:07'),
('37fadf7a-ffa9-4bc7-99d5-cf892c5225fc', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 2, '{\"document_id\":4815,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"title\":\"Testing Dokumen SOP\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-10 perlu disetujui.\",\"icon\":\"bi-patch-check\",\"route\":\"approvals.index\"}', NULL, '2026-08-01 06:14:32', '2026-08-01 06:14:32'),
('3c87fe87-b67e-42fe-b11e-c85ab5f48b9b', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 6, '{\"document_id\":4383,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Masukan Anda MSK-2026-0002 sudah dibalas.\",\"icon\":\"bi-reply\",\"route\":\"documents.published\"}', NULL, '2026-08-03 07:56:50', '2026-08-03 07:56:50'),
('45436b43-4172-4c91-b3b5-d840303c8df7', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":4383,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Masukan baru MSK-2026-0001 pada PPA-ADRO-SOP-ICTMD-01 dari Staff ICTMD.\",\"icon\":\"bi-chat-left-dots\",\"route\":\"documents.published\"}', NULL, '2026-08-03 06:38:40', '2026-08-03 06:38:40'),
('591b0732-5fe1-4cca-8a3b-2b9231609eec', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":3952,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"title\":\"Testing Dokumen SOP\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-10 disetujui dan kini Berlaku.\",\"icon\":\"bi-check-circle\",\"route\":\"documents.index\"}', NULL, '2026-08-01 02:53:25', '2026-08-01 02:53:25'),
('5e0839c6-ca2b-473f-afeb-5dfacb5cdbba', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":4383,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Masukan baru MSK-2026-0002 pada PPA-ADRO-SOP-ICTMD-01 dari Staff ICTMD.\",\"icon\":\"bi-chat-left-dots\",\"route\":\"documents.published\"}', NULL, '2026-08-03 07:54:04', '2026-08-03 07:54:04'),
('6a51735c-5f67-464e-97b2-14614b876160', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":2183,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-05\",\"title\":\"SOP HANDOVER\",\"message\":\"Masukan baru MSK-2026-0003 pada PPA-ADRO-SOP-ICTMD-05 dari Staff ICTMD.\",\"icon\":\"bi-chat-left-dots\",\"route\":\"documents.published\"}', NULL, '2026-08-03 07:56:06', '2026-08-03 07:56:06'),
('6aaef12c-1d70-436e-89ec-8c39b3a71f53', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 679, '{\"document_id\":8536,\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"title\":\"JSA TESTING NEW SESSION\",\"message\":\"Dokumen PPA-ADRO-JSA-ICTMD-06 perlu ditinjau.\",\"icon\":\"bi-clipboard-check\",\"route\":\"review.index\"}', NULL, '2026-08-04 01:14:05', '2026-08-04 01:14:05'),
('73903315-2ea5-4bed-9b45-eb9e60caecf0', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 679, '{\"document_id\":3232,\"doc_number\":\"PPA-ADRO-SOP-SHE-02\",\"title\":\"Pelaporan Insiden & Near Miss\",\"message\":\"Dokumen PPA-ADRO-SOP-SHE-02 disetujui dan kini Berlaku.\",\"icon\":\"bi-check-circle\",\"route\":\"documents.index\"}', NULL, '2026-07-31 04:09:05', '2026-07-31 04:09:05'),
('74438e6e-43b8-4667-96e6-d7274bb2c9a9', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":5247,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-06\",\"title\":\"TEST MD\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-06 disetujui dan kini Berlaku.\",\"icon\":\"bi-check-circle\",\"route\":\"documents.index\"}', NULL, '2026-08-03 03:17:02', '2026-08-03 03:17:02'),
('75715146-4f27-4b4e-9893-583bdf2dade6', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":8536,\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"title\":\"JSA TESTING NEW SESSION\",\"message\":\"Dokumen PPA-ADRO-JSA-ICTMD-06 diajukan revisi (Edisi 1 Rev 4) \\u2014 silakan perbarui lalu kirim ulang.\",\"icon\":\"bi-arrow-repeat\",\"route\":\"documents.index\"}', NULL, '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
('76f301c4-b252-40b6-bb3a-a40b9f8e07f2', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":4383,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-01 disetujui dan kini Berlaku.\",\"icon\":\"bi-check-circle\",\"route\":\"documents.index\"}', NULL, '2026-08-01 02:41:51', '2026-08-01 02:41:51'),
('89d881b6-b810-49e7-9987-067495b84e6b', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 4, '{\"document_id\":4383,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Masukan baru MSK-2026-0001 pada PPA-ADRO-SOP-ICTMD-01 dari Staff ICTMD.\",\"icon\":\"bi-chat-left-dots\",\"route\":\"documents.published\"}', NULL, '2026-08-03 06:38:40', '2026-08-03 06:38:40'),
('8ed70766-286d-43c1-b378-aca9ca536a39', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":8536,\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"title\":\"JSA TESTING NEW SESSION\",\"message\":\"Dokumen PPA-ADRO-JSA-ICTMD-06 disetujui dan kini Berlaku.\",\"icon\":\"bi-check-circle\",\"route\":\"documents.index\"}', NULL, '2026-08-04 01:34:29', '2026-08-04 01:34:29'),
('987e2545-1ff5-4510-9336-597f21dd762c', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":4728,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-01 diajukan revisi (Edisi 1 Rev 1) \\u2014 silakan perbarui lalu kirim ulang.\",\"icon\":\"bi-arrow-repeat\",\"route\":\"documents.index\"}', NULL, '2026-08-01 02:44:22', '2026-08-01 02:44:22'),
('9dc49796-bf09-4931-86ae-e295672cd11c', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 2, '{\"document_id\":5247,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-06\",\"title\":\"TEST MD\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-06 perlu disetujui.\",\"icon\":\"bi-patch-check\",\"route\":\"approvals.index\"}', NULL, '2026-08-03 03:16:38', '2026-08-03 03:16:38'),
('a1b23224-09d5-40e2-8e7e-939e2bcdeabe', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":3952,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"title\":\"Testing Dokumen SOP\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-10 perlu ditinjau.\",\"icon\":\"bi-clipboard-check\",\"route\":\"review.index\"}', NULL, '2026-08-01 02:52:37', '2026-08-01 02:52:37'),
('a7b3a3d9-0d6f-4171-80e4-43177d10453b', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":4815,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"title\":\"Testing Dokumen SOP\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-10 perlu ditinjau.\",\"icon\":\"bi-clipboard-check\",\"route\":\"review.index\"}', NULL, '2026-08-01 06:11:03', '2026-08-01 06:11:03'),
('b3f2ebaa-b45b-4e46-8199-834408d439f0', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":4728,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-01 disetujui dan kini Berlaku.\",\"icon\":\"bi-check-circle\",\"route\":\"documents.index\"}', NULL, '2026-08-03 08:19:26', '2026-08-03 08:19:26'),
('b78e7dfa-4abb-4b66-9752-04f8bc29e430', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":8536,\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"title\":\"JSA TESTING NEW SESSION\",\"message\":\"Dokumen PPA-ADRO-JSA-ICTMD-06 perlu disetujui.\",\"icon\":\"bi-patch-check\",\"route\":\"approvals.index\"}', NULL, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
('b9fc3f0b-c7bd-43ea-8d8c-4ece3187f79c', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":5941,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-07\",\"title\":\"acikodms\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-07 perlu ditinjau.\",\"icon\":\"bi-clipboard-check\",\"route\":\"review.index\"}', NULL, '2026-08-03 03:14:25', '2026-08-03 03:14:25'),
('c5d68c87-e2f2-4e95-a37c-1eb91f37e743', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 2, '{\"document_id\":3952,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"title\":\"Testing Dokumen SOP\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-10 perlu disetujui.\",\"icon\":\"bi-patch-check\",\"route\":\"approvals.index\"}', NULL, '2026-08-01 02:52:51', '2026-08-01 02:52:51'),
('c7656ae4-e423-4b14-a2d8-68c7a129ad50', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 4, '{\"document_id\":4383,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Masukan baru MSK-2026-0002 pada PPA-ADRO-SOP-ICTMD-01 dari Staff ICTMD.\",\"icon\":\"bi-chat-left-dots\",\"route\":\"documents.published\"}', NULL, '2026-08-03 07:54:04', '2026-08-03 07:54:04'),
('c83133dd-46d4-48aa-99ae-906b550a6549', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":8910,\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"title\":\"JSA TESTING NEW SESSION\",\"message\":\"Dokumen PPA-ADRO-JSA-ICTMD-06 disetujui dan kini Berlaku.\",\"icon\":\"bi-check-circle\",\"route\":\"documents.index\"}', NULL, '2026-08-04 02:01:08', '2026-08-04 02:01:08'),
('c88f98a3-e423-4fff-8492-e748feba8da5', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":4815,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"title\":\"Testing Dokumen SOP\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-10 perlu ditinjau.\",\"icon\":\"bi-clipboard-check\",\"route\":\"review.index\"}', NULL, '2026-08-01 06:14:10', '2026-08-01 06:14:10'),
('cdae1866-7ec3-4a11-aa51-9df7823b4375', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 2, '{\"document_id\":4728,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-01 perlu disetujui.\",\"icon\":\"bi-patch-check\",\"route\":\"approvals.index\"}', NULL, '2026-08-01 02:48:21', '2026-08-01 02:48:21'),
('d011ba54-2895-4e3c-930c-248f7c984202', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":4815,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"title\":\"Testing Dokumen SOP\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-10 dikembalikan untuk revisi.\",\"icon\":\"bi-arrow-counterclockwise\",\"route\":\"documents.revisions\"}', NULL, '2026-08-01 06:13:05', '2026-08-01 06:13:05'),
('d022be69-52d3-47ad-9f6f-d041848028da', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":5247,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-06\",\"title\":\"TEST MD\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-06 perlu ditinjau.\",\"icon\":\"bi-clipboard-check\",\"route\":\"review.index\"}', NULL, '2026-08-03 01:12:32', '2026-08-03 01:12:32'),
('d264b6ee-c7e2-4095-abee-fa06288bb668', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 679, '{\"document_id\":8910,\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"title\":\"JSA TESTING NEW SESSION\",\"message\":\"Dokumen PPA-ADRO-JSA-ICTMD-06 perlu ditinjau.\",\"icon\":\"bi-clipboard-check\",\"route\":\"review.index\"}', NULL, '2026-08-04 01:59:08', '2026-08-04 01:59:08'),
('d7835603-f054-494d-b52d-046492857f8c', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":4815,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-10\",\"title\":\"Testing Dokumen SOP\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-10 diajukan revisi (Edisi 1 Rev 1) \\u2014 silakan perbarui lalu kirim ulang.\",\"icon\":\"bi-arrow-repeat\",\"route\":\"documents.index\"}', NULL, '2026-08-01 06:09:24', '2026-08-01 06:09:24'),
('dd879d5b-be1d-46c6-adef-e8d042b8bb1a', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 4, '{\"document_id\":2183,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-05\",\"title\":\"SOP HANDOVER\",\"message\":\"Masukan baru MSK-2026-0003 pada PPA-ADRO-SOP-ICTMD-05 dari Staff ICTMD.\",\"icon\":\"bi-chat-left-dots\",\"route\":\"documents.published\"}', NULL, '2026-08-03 07:56:06', '2026-08-03 07:56:06'),
('e79d442e-50d9-4858-a0ed-38498b98f1ed', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 5, '{\"document_id\":8910,\"doc_number\":\"PPA-ADRO-JSA-ICTMD-06\",\"title\":\"JSA TESTING NEW SESSION\",\"message\":\"Dokumen PPA-ADRO-JSA-ICTMD-06 diajukan revisi (Edisi 2 Rev 0) \\u2014 silakan perbarui lalu kirim ulang.\",\"icon\":\"bi-arrow-repeat\",\"route\":\"documents.index\"}', NULL, '2026-08-04 01:49:24', '2026-08-04 01:49:24'),
('f0a3b22c-1c4f-49c7-80d8-6132a30e9ada', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":4728,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-01 perlu ditinjau.\",\"icon\":\"bi-clipboard-check\",\"route\":\"review.index\"}', NULL, '2026-08-01 02:48:03', '2026-08-01 02:48:03'),
('fd8a16ac-c9b4-4dcb-91f3-74c58be229a8', 'App\\Notifications\\DocumentNotification', 'App\\Models\\User', 3, '{\"document_id\":4383,\"doc_number\":\"PPA-ADRO-SOP-ICTMD-01\",\"title\":\"Penggunaan Radio\",\"message\":\"Dokumen PPA-ADRO-SOP-ICTMD-01 perlu ditinjau.\",\"icon\":\"bi-clipboard-check\",\"route\":\"review.index\"}', '2026-07-31 04:03:18', '2026-07-31 04:02:30', '2026-07-31 04:03:18');

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `permissions`
--

CREATE TABLE `permissions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `guard_name` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `permissions`
--

INSERT INTO `permissions` (`id`, `name`, `guard_name`, `created_at`, `updated_at`) VALUES
(1, 'document.create', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(2, 'document.edit', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(3, 'document.submit', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(4, 'document.delete', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(5, 'document.review', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(6, 'document.approve', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(7, 'document.publish', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(8, 'document.view_department', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(9, 'document.view_scope', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(10, 'document.view_all', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(11, 'user.manage', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(12, 'user.approve_registration', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(13, 'user.create_staff', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(14, 'document.change_status', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(15, 'audit.view', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(16, 'document.request_revision', 'web', '2026-07-12 06:36:15', '2026-07-12 06:36:15'),
(17, 'document.review_jsa', 'web', '2026-07-28 13:23:14', '2026-07-28 13:23:14'),
(18, 'document.review_md', 'web', '2026-08-01 08:08:55', '2026-08-01 08:08:55');

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(1, 'App\\Models\\User', 6, 'mobile', '9e6529bec585031014c31a47af87fb23bbb43ee18ba122c609b5df01b72e7578', '[\"*\"]', '2026-08-01 00:09:19', NULL, '2026-08-01 00:09:18', '2026-08-01 00:09:19'),
(3, 'App\\Models\\User', 6, 'mobile', '18a710322fc0392ff435e546857b0c4f64f11450422444bd9c40f6edfafccf8c', '[\"*\"]', NULL, NULL, '2026-08-01 00:11:13', '2026-08-01 00:11:13'),
(13, 'App\\Models\\User', 6, 'mobile', '54d5dd4fb83633e07b3a6b2fdd44f7c937a6af1a6908561626f83c8fc85c9d5b', '[\"*\"]', '2026-08-01 00:29:07', NULL, '2026-08-01 00:29:06', '2026-08-01 00:29:07'),
(14, 'App\\Models\\User', 6, 'mobile', '4fdc67eb0e4479af28ebef050e499fb60ac8ffe096d13370a4e091795ad74734', '[\"*\"]', '2026-08-01 00:34:43', NULL, '2026-08-01 00:34:43', '2026-08-01 00:34:43'),
(15, 'App\\Models\\User', 6, 'mobile', '04954d3e59dfce07e0f235a4ac1fdbb9eefe8e7d4b3e86b0994e332c4cbba71d', '[\"*\"]', '2026-08-01 00:35:29', NULL, '2026-08-01 00:35:19', '2026-08-01 00:35:29'),
(16, 'App\\Models\\User', 6, 'mobile', '74540e29449a10c6d9c72b0d0c2be0f88ed74bb328d954e15f729dda6a20a756', '[\"*\"]', '2026-08-01 00:36:09', NULL, '2026-08-01 00:36:08', '2026-08-01 00:36:09'),
(17, 'App\\Models\\User', 6, 'mobile', 'cb097b44cdd0ccc194db19c0b623316835e803a20e40d25a90fe8caaf767cbe4', '[\"*\"]', '2026-08-01 00:40:04', NULL, '2026-08-01 00:39:55', '2026-08-01 00:40:04'),
(21, 'App\\Models\\User', 6, 'mobile', '3da44fe720b20b6663c17ddf6fd2b12ac5e53f0dbf2f68ad747f43ee258c4940', '[\"*\"]', NULL, NULL, '2026-08-01 01:15:43', '2026-08-01 01:15:43'),
(22, 'App\\Models\\User', 6, 'mobile', '9adfe6fef4d7f6f3edae6b5391a5be30a77ac3f0a85d28e5446655304ed6527e', '[\"*\"]', '2026-08-01 02:59:28', NULL, '2026-08-01 01:17:34', '2026-08-01 02:59:28'),
(23, 'App\\Models\\User', 6, 'mobile', 'daf447a11009d825b4da180084e9d51fcb3dc16da67a81ee8dcb703f658441ad', '[\"*\"]', '2026-08-01 01:36:39', NULL, '2026-08-01 01:36:31', '2026-08-01 01:36:39'),
(25, 'App\\Models\\User', 6, 'mobile', '54db4bc277a1b951c8f55d262d7ad040d3c975799edab2f4ce5cc44dcb23f775', '[\"*\"]', '2026-08-01 05:00:36', NULL, '2026-08-01 05:00:33', '2026-08-01 05:00:36'),
(74, 'App\\Models\\User', 6, 'mobile', '59ee7578162e0d234af796ecc5aa662133569b6ab4a92e3bf676e707425990dc', '[\"*\"]', '2026-08-03 06:38:40', NULL, '2026-08-03 06:38:39', '2026-08-03 06:38:40'),
(91, 'App\\Models\\User', 6, 'mobile', 'b2496a91cdb89c60b63b54f01eda19bd697e4c53f657cef7f02b24100cda80b1', '[\"*\"]', '2026-08-03 07:58:45', NULL, '2026-08-03 07:53:49', '2026-08-03 07:58:45');

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `document_id` bigint(20) UNSIGNED NOT NULL,
  `reviewer_id` bigint(20) UNSIGNED NOT NULL,
  `revision_round` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `decision` enum('pending','approved','needs_revision') NOT NULL DEFAULT 'pending',
  `summary` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `reviews`
--

INSERT INTO `reviews` (`id`, `document_id`, `reviewer_id`, `revision_round`, `decision`, `summary`, `created_at`, `updated_at`) VALUES
(248, 2037, 3, 0, 'approved', 'Isi bagian lokasi kerja dengan informasi yang jelas dan spesifik mengenai tempat pelaksanaan pekerjaan. Jika ada beberapa lokasi, sebutkan semua lokasi yang relevan.', '2026-07-21 13:28:49', '2026-07-21 13:28:49'),
(249, 2038, 3, 0, 'needs_revision', NULL, '2026-07-21 13:45:06', '2026-07-21 13:45:06'),
(250, 2038, 3, 1, 'approved', NULL, '2026-07-21 13:48:17', '2026-07-21 13:48:17'),
(251, 2039, 3, 0, 'approved', NULL, '2026-07-21 14:42:43', '2026-07-21 14:42:43'),
(260, 2182, 3, 0, 'approved', NULL, '2026-07-23 02:27:48', '2026-07-23 02:27:48'),
(381, 2182, 3, 0, 'approved', NULL, '2026-07-24 08:30:05', '2026-07-24 08:30:05'),
(382, 3228, 3, 0, 'approved', 'iolewfjIOFEWFMIKO', '2026-07-25 01:01:22', '2026-07-25 01:01:22'),
(383, 2183, 3, 0, 'approved', 'Mantap', '2026-07-25 01:07:39', '2026-07-25 01:07:39'),
(384, 3229, 3, 0, 'approved', NULL, '2026-07-25 01:16:49', '2026-07-25 01:16:49'),
(387, 3232, 22, 0, 'approved', NULL, '2026-07-25 03:30:23', '2026-07-25 03:30:23'),
(399, 3233, 22, 0, 'approved', NULL, '2026-07-25 04:15:13', '2026-07-25 04:15:13'),
(450, 4383, 3, 0, 'approved', NULL, '2026-07-31 04:04:21', '2026-07-31 04:04:21'),
(491, 4728, 3, 0, 'approved', NULL, '2026-08-01 02:48:21', '2026-08-01 02:48:21'),
(492, 3952, 3, 0, 'approved', NULL, '2026-08-01 02:52:51', '2026-08-01 02:52:51'),
(503, 4815, 3, 0, 'needs_revision', NULL, '2026-08-01 06:13:05', '2026-08-01 06:13:05'),
(504, 4815, 3, 1, 'approved', NULL, '2026-08-01 06:14:32', '2026-08-01 06:14:32'),
(563, 5247, 3, 0, 'approved', NULL, '2026-08-03 01:13:17', '2026-08-03 01:13:17'),
(668, 5941, 3, 0, 'approved', NULL, '2026-08-03 03:14:47', '2026-08-03 03:14:47'),
(669, 5247, 1294, 0, 'approved', '[Management Development] Sistematika penulisan sesuai.', '2026-08-03 03:16:38', '2026-08-03 03:16:38'),
(1274, 8536, 2, 0, 'needs_revision', '[Pengaju Revisi] jelel', '2026-08-04 01:12:28', '2026-08-04 01:12:28'),
(1311, 8536, 679, 0, 'approved', NULL, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(1345, 8910, 3, 0, 'needs_revision', '[Pengaju Revisi] jelek', '2026-08-04 01:49:24', '2026-08-04 01:49:24'),
(1412, 8910, 679, 0, 'approved', 'SIP', '2026-08-04 02:00:08', '2026-08-04 02:00:08');

-- --------------------------------------------------------

--
-- Table structure for table `review_annotations`
--

CREATE TABLE `review_annotations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `review_id` bigint(20) UNSIGNED NOT NULL,
  `section_key` varchar(255) NOT NULL,
  `item_ref` varchar(255) DEFAULT NULL,
  `verdict` enum('sesuai','perlu_revisi') DEFAULT NULL,
  `severity` enum('info','minor','major','critical') NOT NULL DEFAULT 'minor',
  `comment` text DEFAULT NULL,
  `ai_generated` tinyint(1) NOT NULL DEFAULT 0,
  `ai_adopted` tinyint(1) NOT NULL DEFAULT 0,
  `resolved` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `review_annotations`
--

INSERT INTO `review_annotations` (`id`, `review_id`, `section_key`, `item_ref`, `verdict`, `severity`, `comment`, `ai_generated`, `ai_adopted`, `resolved`, `created_at`, `updated_at`) VALUES
(31, 503, 'definisi', '0', NULL, 'minor', 'Hapus salah satu definisi \'Handover\' untuk menghindari redundansi dan meningkatkan kejelasan.', 1, 1, 0, '2026-08-01 06:13:05', '2026-08-01 06:13:05'),
(32, 503, 'aktivitas', '0', NULL, 'minor', 'Gunakan istilah yang konsisten di seluruh bagian aktivitas untuk menghindari kebingungan, misalnya, selalu gunakan \'Pemberi\' dan \'Penerima\'.', 1, 1, 0, '2026-08-01 06:13:05', '2026-08-01 06:13:05'),
(171, 1311, 'analisa', 'L0-B0-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(172, 1311, 'analisa', 'L0-B0-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(173, 1311, 'analisa', 'L0-B0-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(174, 1311, 'analisa', 'L0-B1-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(175, 1311, 'analisa', 'L0-B1-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(176, 1311, 'analisa', 'L0-B1-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(177, 1311, 'analisa', 'L0-B2-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(178, 1311, 'analisa', 'L1-B0-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(179, 1311, 'analisa', 'L1-B0-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(180, 1311, 'analisa', 'L1-B0-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(181, 1311, 'analisa', 'L1-B1-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(182, 1311, 'analisa', 'L1-B1-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(183, 1311, 'analisa', 'L1-B1-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(184, 1311, 'analisa', 'L1-B2-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(185, 1311, 'analisa', 'L2-B0-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(186, 1311, 'analisa', 'L2-B0-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(187, 1311, 'analisa', 'L2-B0-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(188, 1311, 'analisa', 'L2-B1-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(189, 1311, 'analisa', 'L2-B2-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(190, 1311, 'analisa', 'L2-B2-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(191, 1311, 'analisa', 'L2-B2-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(192, 1311, 'analisa', 'L3-B0-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(193, 1311, 'analisa', 'L3-B0-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(194, 1311, 'analisa', 'L3-B0-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(195, 1311, 'analisa', 'L3-B0-P3', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(196, 1311, 'analisa', 'L3-B1-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(197, 1311, 'analisa', 'L3-B1-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(198, 1311, 'analisa', 'L3-B1-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(199, 1311, 'analisa', 'L3-B1-P3', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 01:33:49', '2026-08-04 01:33:49'),
(238, 1412, 'analisa', 'L0-B0-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(239, 1412, 'analisa', 'L0-B0-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(240, 1412, 'analisa', 'L0-B0-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(241, 1412, 'analisa', 'L0-B1-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(242, 1412, 'analisa', 'L0-B1-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(243, 1412, 'analisa', 'L0-B1-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(244, 1412, 'analisa', 'L0-B2-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(245, 1412, 'analisa', 'L1-B0-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(246, 1412, 'analisa', 'L1-B0-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(247, 1412, 'analisa', 'L1-B0-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(248, 1412, 'analisa', 'L1-B1-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(249, 1412, 'analisa', 'L1-B1-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(250, 1412, 'analisa', 'L1-B1-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(251, 1412, 'analisa', 'L1-B2-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(252, 1412, 'analisa', 'L2-B0-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(253, 1412, 'analisa', 'L2-B0-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(254, 1412, 'analisa', 'L2-B0-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(255, 1412, 'analisa', 'L2-B1-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(256, 1412, 'analisa', 'L2-B2-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(257, 1412, 'analisa', 'L2-B2-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(258, 1412, 'analisa', 'L2-B2-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(259, 1412, 'analisa', 'L3-B0-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(260, 1412, 'analisa', 'L3-B0-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(261, 1412, 'analisa', 'L3-B0-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(262, 1412, 'analisa', 'L3-B0-P3', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(263, 1412, 'analisa', 'L3-B1-P0', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(264, 1412, 'analisa', 'L3-B1-P1', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(265, 1412, 'analisa', 'L3-B1-P2', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08'),
(266, 1412, 'analisa', 'L3-B1-P3', 'sesuai', 'minor', NULL, 0, 0, 0, '2026-08-04 02:00:08', '2026-08-04 02:00:08');

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `guard_name` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id`, `name`, `guard_name`, `created_at`, `updated_at`) VALUES
(1, 'admin_it', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(2, 'pimpinan', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(3, 'section_head', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(4, 'group_leader', 'web', '2026-07-12 00:37:14', '2026-07-12 00:37:14'),
(6, 'staff', 'web', '2026-07-12 06:36:16', '2026-07-12 06:36:16'),
(7, 'departemen_head', 'web', '2026-07-15 14:29:48', '2026-07-15 14:29:48'),
(8, 'management_development', 'web', '2026-08-01 08:08:56', '2026-08-01 08:08:56');

-- --------------------------------------------------------

--
-- Table structure for table `role_has_permissions`
--

CREATE TABLE `role_has_permissions` (
  `permission_id` bigint(20) UNSIGNED NOT NULL,
  `role_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `role_has_permissions`
--

INSERT INTO `role_has_permissions` (`permission_id`, `role_id`) VALUES
(1, 1),
(1, 4),
(2, 1),
(2, 4),
(3, 1),
(3, 4),
(4, 1),
(4, 4),
(5, 1),
(5, 3),
(5, 7),
(6, 1),
(6, 2),
(6, 3),
(6, 7),
(7, 1),
(7, 2),
(8, 1),
(8, 3),
(8, 4),
(8, 6),
(8, 7),
(9, 1),
(10, 1),
(10, 2),
(10, 8),
(11, 1),
(12, 1),
(12, 2),
(12, 3),
(12, 4),
(12, 7),
(13, 1),
(14, 1),
(15, 1),
(15, 2),
(15, 3),
(15, 4),
(15, 7),
(15, 8),
(16, 1),
(16, 2),
(16, 3),
(16, 7),
(17, 1),
(17, 4),
(18, 1),
(18, 8);

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('DLsbQdyDX40H6rO4AelyjUpFnK3AFdR1ke96bxeZ', 3, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36', 'YTo0OntzOjY6Il90b2tlbiI7czo0MDoidjJsbWlDbDFBMlZwa00zZHV2UkEzdWE4MGMzSFlWZTY2MmlmbGpleiI7czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MzE6Imh0dHA6Ly8xMjcuMC4wLjE6OTA5MC9kYXNoYm9hcmQiO3M6NToicm91dGUiO3M6OToiZGFzaGJvYXJkIjt9czo1MDoibG9naW5fd2ViXzU5YmEzNmFkZGMyYjJmOTQwMTU4MGYwMTRjN2Y1OGVhNGUzMDk4OWQiO2k6Mzt9', 1785771798),
('hGWeLOFnTPo5d3JXbgyZhHwHarsrWQFXm8jDXASB', 3, '127.0.0.1', 'curl/8.21.0', 'YTo0OntzOjY6Il90b2tlbiI7czo0MDoiQUVqNWhydldUYzVKeGpNVW4yWEVyUTBRbkFtY0hPakNxZFhCSWhLdCI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MzE6Imh0dHA6Ly8xMjcuMC4wLjE6ODAxMi9kYXNoYm9hcmQiO3M6NToicm91dGUiO3M6OToiZGFzaGJvYXJkIjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319czo1MDoibG9naW5fd2ViXzU5YmEzNmFkZGMyYjJmOTQwMTU4MGYwMTRjN2Y1OGVhNGUzMDk4OWQiO2k6Mzt9', 1785767674),
('Jvn3wgD53pGrVEQP93R52CqHr5dfKDzOBhI2IGCA', 1294, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36', 'YTo0OntzOjY6Il90b2tlbiI7czo0MDoiNjl5bUlyNVZmVW9LQXFiR1FNVEoyVnJjQmZaRmVUQXFZMTZVSnl1ZCI7czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MzE6Imh0dHA6Ly8xMjcuMC4wLjE6OTA5MC9yZXZpZXctbWQiO3M6NToicm91dGUiO3M6OToicmV2aWV3Lm1kIjt9czo1MDoibG9naW5fd2ViXzU5YmEzNmFkZGMyYjJmOTQwMTU4MGYwMTRjN2Y1OGVhNGUzMDk4OWQiO2k6MTI5NDt9', 1785808902),
('oR5UgigF668gFHDJMpILvAuZXsUMa49pMZSYANIH', 5, '127.0.0.1', 'curl/8.21.0', 'YTo0OntzOjY6Il90b2tlbiI7czo0MDoiVDl3d0l3TmhlVWdQbmVSM2FaaVkyZWw2bTVxSDZnY3hyeDZMczR4OCI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6NTM6Imh0dHA6Ly8xMjcuMC4wLjE6ODAxMi9kb2N1bWVudHMvNTUwNi9lZGl0P3ZpZXdfc3RlcD0yIjtzOjU6InJvdXRlIjtzOjE0OiJkb2N1bWVudHMuZWRpdCI7fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fXM6NTA6ImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjtpOjU7fQ==', 1785767692);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `username` varchar(255) DEFAULT NULL,
  `nrp` varchar(255) DEFAULT NULL,
  `jabatan` varchar(255) DEFAULT NULL,
  `jabatan_diajukan` varchar(100) DEFAULT NULL,
  `nomor_hp` varchar(255) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `department_id` bigint(20) UNSIGNED DEFAULT NULL,
  `status` enum('pending','active','rejected') NOT NULL DEFAULT 'pending',
  `ai_review_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `username`, `nrp`, `jabatan`, `jabatan_diajukan`, `nomor_hp`, `email`, `photo_path`, `email_verified_at`, `password`, `department_id`, `status`, `ai_review_enabled`, `remember_token`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Admin IT', NULL, 'ADM-0001', NULL, NULL, NULL, NULL, NULL, '2026-08-01 09:50:18', '$2y$12$nOnFwxoeOmvtIPFGNMr/CuJYm2oiTWYFpj/3Cyc4OiaVlssshj.Xu', 5, 'active', 1, NULL, '2026-07-18 08:14:18', '2026-08-01 09:50:18', NULL),
(2, 'Wahyu Binuko', NULL, 'PJO-0001', 'pimpinan', NULL, NULL, NULL, NULL, '2026-08-01 09:50:19', '$2y$12$OZ1AQOXJcNzXRk9/PztSi.S/5QKxDPgTkuKLqrIDBRvPVAuZj22ai', NULL, 'active', 1, NULL, '2026-07-18 08:14:18', '2026-08-01 09:50:19', NULL),
(3, 'Arisal Farzan', NULL, 'SH-0001', 'section_head', NULL, NULL, NULL, NULL, '2026-08-01 09:50:19', '$2y$12$NYxcGi34KLxtCHvvwdrB5u5NeZyjdjPTJeO/9oAoakAdm3P5Y2R0q', 5, 'active', 1, NULL, '2026-07-18 08:14:19', '2026-08-01 09:50:19', NULL),
(4, 'Dwi Hendra', NULL, 'DH-0001', 'departemen_head', NULL, NULL, NULL, NULL, '2026-08-01 09:50:20', '$2y$12$5xuzUtjbwWXv0WTlI0RhvOGqu7dHP3TOaJpnbErcJaE.lSG05qF16', 5, 'active', 1, NULL, '2026-07-18 08:14:19', '2026-08-01 09:50:20', NULL),
(5, 'Angga Margi Saputro', NULL, 'GL-0001', 'group_leader', NULL, NULL, NULL, NULL, '2026-08-01 09:50:20', '$2y$12$a3coZWtyLiTDc6EN1K4wseixply7tFtdZYHI1ZqURRL6fzafqP3ly', 5, 'active', 1, 'uWBwuyZvtti5Wd71m79iFgJH8fJVqEIzgDUBvC92KHxFXawic8aroOMONmY3', '2026-07-18 08:14:20', '2026-08-01 09:50:20', NULL),
(6, 'Staff ICTMD', NULL, 'STF-0001', 'staff', NULL, NULL, NULL, NULL, '2026-08-01 09:50:20', '$2y$12$0AnKq5muDruKRGN/CppWpe33HGKZfbyzA6EfZD64Km1XAb7OklC92', 5, 'active', 1, NULL, '2026-07-18 08:14:20', '2026-08-01 09:50:20', NULL),
(22, 'SHEHS-0001', NULL, 'SHEHS-0001', 'section_head', NULL, '085753097927', NULL, NULL, NULL, '$2y$12$9EhP92O5YDM.7wyJ0eiacuX6HGs3gIwZZK4tIgxJ38BgyvUiJCOXy', 1, 'active', 1, NULL, '2026-07-18 08:23:27', '2026-07-18 08:23:27', NULL),
(474, 'T.M. Fathin Rifat', NULL, 'GLICT-0002', 'group_leader', NULL, '085753097927', 'GLICT-0002@gmail.com', NULL, NULL, '$2y$12$xUW.Ls.quC38LXzyJRPd6.EBMiYR5/uNvT63.quvY6L4OkKtlM8Ge', 5, 'active', 1, NULL, '2026-07-23 00:18:16', '2026-07-23 00:18:16', NULL),
(679, 'GLSHE-0001', NULL, 'GLSHE-0001', 'group_leader', NULL, '085753097927', 'GLSHE-0001@gmail.com', NULL, NULL, '$2y$12$g6yw6hQn7CbLPEvB2tHbd.uGyjOr249CqloXHLFMhJ9suG7usDIq6', 1, 'active', 1, NULL, '2026-07-25 02:23:38', '2026-07-25 02:23:38', NULL),
(892, 'Ahmad Firja', NULL, '250504', 'staff', 'Magang', '08123456789', NULL, NULL, NULL, '$2y$12$XEYYyQmkrLxfGCYmbBudNezQqC1QUvTD2kqw87nncwc0d453upCVu', 5, 'pending', 1, NULL, '2026-07-31 03:31:05', '2026-07-31 03:31:05', NULL),
(1294, 'Management Development', NULL, 'MD-0001', NULL, NULL, NULL, NULL, NULL, '2026-08-01 09:50:20', '$2y$12$XEWMEWbaJ5RpOT1lMXMHd.loAfCOkNwRGcavgLsRtfs6b2i19S/86', 5, 'active', 0, NULL, '2026-08-01 09:50:20', '2026-08-04 01:37:05', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `user_off_days`
--

CREATE TABLE `user_off_days` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `jenis` enum('cuti','off_day','dinas_luar') NOT NULL DEFAULT 'cuti',
  `mulai` date NOT NULL,
  `sampai` date NOT NULL,
  `catatan` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user_off_days`
--

INSERT INTO `user_off_days` (`id`, `user_id`, `jenis`, `mulai`, `sampai`, `catatan`, `created_at`, `updated_at`) VALUES
(58, 2, 'off_day', '2026-08-04', '2026-08-07', NULL, '2026-08-04 00:41:20', '2026-08-04 00:41:20');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `approvals`
--
ALTER TABLE `approvals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `approvals_document_id_foreign` (`document_id`),
  ADD KEY `approvals_approver_id_index` (`approver_id`);

--
-- Indexes for table `attachments`
--
ALTER TABLE `attachments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `attachments_document_id_foreign` (`document_id`);

--
-- Indexes for table `attachment_comments`
--
ALTER TABLE `attachment_comments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `attachment_comments_attachment_id_foreign` (`attachment_id`),
  ADD KEY `attachment_comments_user_id_foreign` (`user_id`);

--
-- Indexes for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `audit_logs_user_id_index` (`user_id`),
  ADD KEY `audit_logs_document_id_index` (`document_id`),
  ADD KEY `audit_logs_action_index` (`action`),
  ADD KEY `audit_logs_created_at_index` (`created_at`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Indexes for table `departments`
--
ALTER TABLE `departments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `departments_code_unique` (`code`);

--
-- Indexes for table `documents`
--
ALTER TABLE `documents`
  ADD PRIMARY KEY (`id`),
  ADD KEY `documents_document_type_id_foreign` (`document_type_id`),
  ADD KEY `documents_revises_document_id_foreign` (`revises_document_id`),
  ADD KEY `documents_doc_number_temp_index` (`doc_number_temp`),
  ADD KEY `documents_doc_number_final_index` (`doc_number_final`),
  ADD KEY `documents_doc_number_index` (`doc_number`),
  ADD KEY `documents_department_id_index` (`department_id`),
  ADD KEY `documents_status_index` (`status`),
  ADD KEY `documents_reviewer_id_index` (`reviewer_id`),
  ADD KEY `documents_approver_id_index` (`approver_id`),
  ADD KEY `documents_created_by_index` (`created_by`);

--
-- Indexes for table `document_authors`
--
ALTER TABLE `document_authors`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `document_authors_document_id_user_id_unique` (`document_id`,`user_id`),
  ADD KEY `document_authors_user_id_foreign` (`user_id`);

--
-- Indexes for table `document_contents`
--
ALTER TABLE `document_contents`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `document_contents_document_id_section_key_unique` (`document_id`,`section_key`),
  ADD KEY `document_contents_section_key_index` (`section_key`);

--
-- Indexes for table `document_feedback`
--
ALTER TABLE `document_feedback`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `document_feedback_feedback_number_unique` (`feedback_number`),
  ADD KEY `document_feedback_user_id_foreign` (`user_id`),
  ADD KEY `document_feedback_replied_by_foreign` (`replied_by`),
  ADD KEY `document_feedback_revision_document_id_foreign` (`revision_document_id`),
  ADD KEY `document_feedback_document_id_status_index` (`document_id`,`status`),
  ADD KEY `document_feedback_status_index` (`status`);

--
-- Indexes for table `document_types`
--
ALTER TABLE `document_types`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `document_types_code_unique` (`code`);

--
-- Indexes for table `document_versions`
--
ALTER TABLE `document_versions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `document_versions_document_id_foreign` (`document_id`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  ADD KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`);

--
-- Indexes for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  ADD KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `notifications_notifiable_type_notifiable_id_index` (`notifiable_type`,`notifiable_id`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `permissions`
--
ALTER TABLE `permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`id`),
  ADD KEY `reviews_document_id_foreign` (`document_id`),
  ADD KEY `reviews_reviewer_id_index` (`reviewer_id`);

--
-- Indexes for table `review_annotations`
--
ALTER TABLE `review_annotations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `review_annotations_review_id_foreign` (`review_id`),
  ADD KEY `review_annotations_section_key_index` (`section_key`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `roles_name_guard_name_unique` (`name`,`guard_name`);

--
-- Indexes for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`role_id`),
  ADD KEY `role_has_permissions_role_id_foreign` (`role_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_username_unique` (`username`),
  ADD UNIQUE KEY `users_nrp_unique` (`nrp`),
  ADD UNIQUE KEY `users_email_unique` (`email`),
  ADD KEY `users_department_id_index` (`department_id`),
  ADD KEY `users_status_index` (`status`);

--
-- Indexes for table `user_off_days`
--
ALTER TABLE `user_off_days`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_off_days_user_id_mulai_sampai_index` (`user_id`,`mulai`,`sampai`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `approvals`
--
ALTER TABLE `approvals`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=571;

--
-- AUTO_INCREMENT for table `attachments`
--
ALTER TABLE `attachments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=209;

--
-- AUTO_INCREMENT for table `attachment_comments`
--
ALTER TABLE `attachment_comments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8498;

--
-- AUTO_INCREMENT for table `departments`
--
ALTER TABLE `departments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=104;

--
-- AUTO_INCREMENT for table `documents`
--
ALTER TABLE `documents`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9237;

--
-- AUTO_INCREMENT for table `document_authors`
--
ALTER TABLE `document_authors`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9391;

--
-- AUTO_INCREMENT for table `document_contents`
--
ALTER TABLE `document_contents`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7665;

--
-- AUTO_INCREMENT for table `document_feedback`
--
ALTER TABLE `document_feedback`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=491;

--
-- AUTO_INCREMENT for table `document_types`
--
ALTER TABLE `document_types`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `document_versions`
--
ALTER TABLE `document_versions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1073;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT for table `permissions`
--
ALTER TABLE `permissions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=146;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1413;

--
-- AUTO_INCREMENT for table `review_annotations`
--
ALTER TABLE `review_annotations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=267;

--
-- AUTO_INCREMENT for table `roles`
--
ALTER TABLE `roles`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3883;

--
-- AUTO_INCREMENT for table `user_off_days`
--
ALTER TABLE `user_off_days`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=141;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `approvals`
--
ALTER TABLE `approvals`
  ADD CONSTRAINT `approvals_document_id_foreign` FOREIGN KEY (`document_id`) REFERENCES `documents` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `attachments`
--
ALTER TABLE `attachments`
  ADD CONSTRAINT `attachments_document_id_foreign` FOREIGN KEY (`document_id`) REFERENCES `documents` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `attachment_comments`
--
ALTER TABLE `attachment_comments`
  ADD CONSTRAINT `attachment_comments_attachment_id_foreign` FOREIGN KEY (`attachment_id`) REFERENCES `attachments` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `attachment_comments_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `documents`
--
ALTER TABLE `documents`
  ADD CONSTRAINT `documents_document_type_id_foreign` FOREIGN KEY (`document_type_id`) REFERENCES `document_types` (`id`),
  ADD CONSTRAINT `documents_revises_document_id_foreign` FOREIGN KEY (`revises_document_id`) REFERENCES `documents` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `document_authors`
--
ALTER TABLE `document_authors`
  ADD CONSTRAINT `document_authors_document_id_foreign` FOREIGN KEY (`document_id`) REFERENCES `documents` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `document_authors_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `document_contents`
--
ALTER TABLE `document_contents`
  ADD CONSTRAINT `document_contents_document_id_foreign` FOREIGN KEY (`document_id`) REFERENCES `documents` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `document_feedback`
--
ALTER TABLE `document_feedback`
  ADD CONSTRAINT `document_feedback_document_id_foreign` FOREIGN KEY (`document_id`) REFERENCES `documents` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `document_feedback_replied_by_foreign` FOREIGN KEY (`replied_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `document_feedback_revision_document_id_foreign` FOREIGN KEY (`revision_document_id`) REFERENCES `documents` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `document_feedback_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `document_versions`
--
ALTER TABLE `document_versions`
  ADD CONSTRAINT `document_versions_document_id_foreign` FOREIGN KEY (`document_id`) REFERENCES `documents` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_document_id_foreign` FOREIGN KEY (`document_id`) REFERENCES `documents` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `review_annotations`
--
ALTER TABLE `review_annotations`
  ADD CONSTRAINT `review_annotations_review_id_foreign` FOREIGN KEY (`review_id`) REFERENCES `reviews` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_off_days`
--
ALTER TABLE `user_off_days`
  ADD CONSTRAINT `user_off_days_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
