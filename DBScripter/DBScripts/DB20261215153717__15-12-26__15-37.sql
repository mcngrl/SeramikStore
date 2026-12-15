-- ===============================================
-- FULL DATABASE SCRIPT
-- Generated: 15.12.2026 15:37:20
-- ===============================================

-- ===============================
-- dbo.AdminFcmTokens
-- ===============================

IF OBJECT_ID('dbo.AdminFcmTokens', 'U') IS NOT NULL
    DROP TABLE [dbo].[AdminFcmTokens]
GO
CREATE TABLE [dbo].[AdminFcmTokens] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [Token] nvarchar(500) NOT NULL,
   [CreatedAt] datetime NULL,
   [UserAgent] nvarchar(500) NULL,
   [DeviceName] nvarchar(100) NULL,
   [LastUpdated] datetime NULL,
   [UserName] nvarchar(100) NULL
)
GO

ALTER TABLE [dbo].[AdminFcmTokens]
ADD CONSTRAINT [PK__AdminFcm__3214EC07B1D92C07]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[AdminFcmTokens] ON
INSERT INTO [dbo].[AdminFcmTokens] ([Id], [Token], [CreatedAt], [UserAgent], [DeviceName], [LastUpdated], [UserName])
VALUES
(6, N'emSXmeN_6PfGLe3ur4JabV:APA91bEW3U5C7A-MgS0aBMklCnZAAteVznw1qsjAMZd1aTnHl_YQe_sUoCdCG0LHBYieTXC1_IIMZMXTZoKRwHeAnqokGGcjms9aWVC-F1K9kBdeFelCkFI', '2026-05-17T20:08:54', N'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/148.0.0.0 Safari/537.36 Edg/148.0.0.0', N'Windows PC', '2026-05-17T20:08:54', N'admin@admin.com')
GO
SET IDENTITY_INSERT [dbo].[AdminFcmTokens] OFF

-- ===============================
-- dbo.AppLogs
-- ===============================

IF OBJECT_ID('dbo.AppLogs', 'U') IS NOT NULL
    DROP TABLE [dbo].[AppLogs]
GO
CREATE TABLE [dbo].[AppLogs] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [LogDate] datetime NOT NULL,
   [LogLevel] nvarchar(20) NOT NULL,
   [Module] nvarchar(100) NULL,
   [Action] nvarchar(200) NULL,
   [Message] nvarchar(MAX) NULL,
   [Exception] nvarchar(MAX) NULL,
   [UserId] int NULL,
   [UserName] nvarchar(100) NULL,
   [IpAddress] nvarchar(50) NULL
)
GO

ALTER TABLE [dbo].[AppLogs]
ADD CONSTRAINT [PK__AppLogs__3214EC075FFB01A7]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[AppLogs] ON
INSERT INTO [dbo].[AppLogs] ([Id], [LogDate], [LogLevel], [Module], [Action], [Message], [Exception], [UserId], [UserName], [IpAddress])
VALUES
(1, '2026-05-17T19:44:51', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: mehmetcangurel@gmail.com | Subject: Bağlantınız', NULL, NULL, NULL, NULL),
(2, '2026-05-17T19:55:56', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🔔 Test Bildirimi body:Bu bir test bildirimidir. Tarih: 17.05.2026 19:55:56', NULL, 2003, N'admin@admin.com', N'::1'),
(3, '2026-05-17T19:55:57', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/cb52b683-364b-47a9-89db-6d6274f546ce', NULL, 2003, N'admin@admin.com', N'::1'),
(4, '2026-05-17T19:56:04', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🔔 Test Bildirimi body:Bu bir test bildirimidir. Tarih: 17.05.2026 19:56:04', NULL, 2003, N'admin@admin.com', N'::1'),
(5, '2026-05-17T19:56:04', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/1fd6fb31-eb95-4d6b-8312-424216c7a079', NULL, 2003, N'admin@admin.com', N'::1'),
(6, '2026-05-17T19:56:15', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: admin@admin.com | Subject: Test Email  ', NULL, 2003, N'admin@admin.com', N'::1'),
(7, '2026-05-17T20:09:27', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🔔 Test Bildirimi body:Bu bir test bildirimidir. Tarih: 17.05.2026 20:09:27', NULL, 2003, N'admin@admin.com', N'::1'),
(8, '2026-05-17T20:09:28', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/107aaf90-dc76-42aa-b800-4184520a1d7b', NULL, 2003, N'admin@admin.com', N'::1'),
(9, '2026-05-19T21:35:56', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Hayal Dünyası ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(10, '2026-05-19T21:35:57', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/16bca2b7-eddc-4b5e-b2a2-7375b84127ae', NULL, 2003, N'admin@admin.com', N'::1'),
(11, '2026-05-19T22:01:53', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine asd ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(12, '2026-05-19T22:01:53', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/9bfe992d-b987-42a8-96b4-a7310e320510', NULL, 2003, N'admin@admin.com', N'::1'),
(13, '2026-05-19T22:02:03', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🛍️ Yeni Sipariş! body:Can Gürel, #1005 nolu siparişi oluşturdu.', NULL, 2003, N'admin@admin.com', N'::1'),
(14, '2026-05-19T22:02:03', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/6c020a93-b629-482b-8dd1-3ea3e6a02d4f', NULL, 2003, N'admin@admin.com', N'::1'),
(15, '2026-05-19T22:35:26', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Hayal Dünyası ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(16, '2026-05-19T22:35:26', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/e39052c9-ad88-4def-9548-4e529368b865', NULL, 2003, N'admin@admin.com', N'::1'),
(17, '2026-05-19T22:35:39', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🛍️ Yeni Sipariş! body:Can Gürel, #1006 nolu siparişi oluşturdu.', NULL, 2003, N'admin@admin.com', N'::1'),
(18, '2026-05-19T22:35:39', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/56c7c88a-49b6-4d0f-abe2-eb84dde1875a', NULL, 2003, N'admin@admin.com', N'::1'),
(19, '2026-05-21T22:33:24', N'ERROR', N'Email', N'SendAsync', N'Email gönderilemedi. To: mehmetcangurel@gmail.com | Subject: Bağlantınız | Hata: Value cannot be null. (Parameter ''input'')', NULL, NULL, NULL, NULL),
(20, '2026-05-21T22:36:56', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: mehmetcangurel@gmail.com | Subject: Bağlantınız | Id: 702b0be7-2acc-4fde-9765-65a06f194521', NULL, NULL, NULL, NULL),
(21, '2026-05-21T22:43:18', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: mehmetcangurel@gmail.com | Subject: Bağlantınız | Id: 84f8c9dc-8a03-4ff1-9876-b72aea13f623', NULL, NULL, NULL, NULL),
(22, '2026-05-21T22:47:40', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: mehmetcangurel@gmail.com | Subject: Bağlantınız | Id: 6f96022f-ab0a-484e-9a71-05fb12259005', NULL, NULL, NULL, NULL),
(23, '2026-05-21T22:58:22', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: mehmetcangurel@gmail.com | Subject: Bağlantınız | Id: 717e1352-fe59-4e9d-8e2f-696cbb746b04', NULL, NULL, NULL, NULL),
(24, '2026-05-21T23:27:10', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: mehmetcangurel@gmail.com | Subject: Bağlantınız | Id: 698b9e34-8e8f-49b9-b933-ce1eaed85a53', NULL, NULL, NULL, NULL),
(25, '2026-05-21T23:57:05', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: mehmetcangurel@gmail.com | Subject: Bağlantınız | Id: ae260f99-310f-4d50-a0c2-2765d68383ee', NULL, NULL, NULL, NULL),
(26, '2026-11-11T22:14:42', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: admin@admin.com | Subject: Test Email   | Id: 01a1cc08-a8fe-7479-aecf-b54a40882a59', NULL, 2003, N'admin@admin.com', N'::1'),
(27, '2026-11-11T22:16:03', N'SUCCESS', N'Email', N'SendAsync', N'Email gönderildi. To: mehmetcangurel@gmail.com | Subject: Bağlantınız | Id: 01a1cc09-dbb6-7272-ba3c-d10f2c997a42', NULL, NULL, NULL, NULL),
(1026, '2026-11-27T21:14:16', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Ali Veli sepetine Hayal Dünyası ekledi.', NULL, 2004, N'customer@customer.com', N'::1'),
(1027, '2026-11-27T21:14:17', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/e60a7324-e583-4e0a-ad65-1c6ce759bba5', NULL, 2004, N'customer@customer.com', N'::1'),
(1028, '2026-11-27T21:22:46', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Misafir sepetine Hayal Dünyası ekledi.', NULL, NULL, NULL, N'::1'),
(1029, '2026-11-27T21:22:47', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/2df67333-92bc-4fb0-a2fa-95355f46f05d', NULL, NULL, NULL, N'::1'),
(1030, '2026-11-27T21:23:21', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Ali Veli sepetine Hayal Dünyası ekledi.', NULL, 2004, N'customer@customer.com', N'::1'),
(1031, '2026-11-27T21:23:21', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/517b8211-5e66-4321-b151-153ce8fb4e0b', NULL, 2004, N'customer@customer.com', N'::1'),
(1032, '2026-11-27T21:29:59', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Ali Veli sepetine Hayal Dünyası ekledi.', NULL, 2004, N'customer@customer.com', N'::1'),
(1033, '2026-11-27T21:30:00', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/c2a281ce-3ed9-4925-b72f-f5465538f19f', NULL, 2004, N'customer@customer.com', N'::1'),
(1034, '2026-11-27T21:32:52', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1008 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1035, '2026-11-27T21:32:53', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/995a499e-f030-4db0-9cc2-db3bef60ed30', NULL, NULL, NULL, N'::1'),
(1036, '2026-11-27T21:34:00', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Ali Veli sepetine Hayal Dünyası ekledi.', NULL, 2004, N'customer@customer.com', N'::1'),
(1037, '2026-11-27T21:34:00', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/a4632085-6a7d-4bb9-871d-bfb0df8ef065', NULL, 2004, N'customer@customer.com', N'::1'),
(1038, '2026-11-27T21:34:40', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🛍️ Yeni Sipariş! body:Ali Veli, #1009 nolu siparişi oluşturdu.', NULL, 2004, N'customer@customer.com', N'::1'),
(1039, '2026-11-27T21:34:40', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/4e13f577-68e9-4e8f-b7f9-37670245aada', NULL, 2004, N'customer@customer.com', N'::1'),
(1040, '2026-11-27T21:55:34', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Yeniden Kahve ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1041, '2026-11-27T21:55:35', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/72bc89f3-7e9f-4037-9e8c-bb008bc6f4b6', NULL, 2003, N'admin@admin.com', N'::1'),
(1042, '2026-11-27T22:03:28', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Yeniden Kahve ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1043, '2026-11-27T22:03:29', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/40313f55-9297-4018-a657-e523a1ee0867', NULL, 2003, N'admin@admin.com', N'::1'),
(1044, '2026-11-27T22:05:11', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1010 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1045, '2026-11-27T22:05:11', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/2c0a7e83-ea8f-4613-9bc4-93eab6e996fc', NULL, NULL, NULL, N'::1'),
(1046, '2026-11-27T22:12:41', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1047, '2026-11-27T22:12:42', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/4f8fa043-48fa-4c8b-a230-fa563a0d353e', NULL, 2003, N'admin@admin.com', N'::1'),
(1048, '2026-11-27T22:14:03', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1011 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1049, '2026-11-27T22:14:03', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/64e39872-e6b9-40b5-917f-0c415fcc3ee7', NULL, NULL, NULL, N'::1'),
(1050, '2026-11-27T22:14:39', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1051, '2026-11-27T22:14:40', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/9123d8ed-4157-4be2-b682-44bc25a68d73', NULL, 2003, N'admin@admin.com', N'::1'),
(1052, '2026-11-27T22:15:30', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1012 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1053, '2026-11-27T22:15:30', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/eb0f2899-46f2-44a4-b68d-ef1dcae05dc8', NULL, NULL, NULL, N'::1'),
(1054, '2026-11-27T22:17:30', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1055, '2026-11-27T22:17:30', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/f95893e3-1bda-4186-ac7b-c822e287c2d1', NULL, 2003, N'admin@admin.com', N'::1'),
(1056, '2026-11-27T22:20:15', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1057, '2026-11-27T22:20:16', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/90c55fb9-c6ad-4402-a5b3-e3cc39a916de', NULL, 2003, N'admin@admin.com', N'::1'),
(1058, '2026-11-27T22:26:35', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1059, '2026-11-27T22:26:36', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/ce6e93d2-f9d4-4a99-9f07-1c0891285282', NULL, 2003, N'admin@admin.com', N'::1'),
(1060, '2026-11-27T22:27:14', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1015 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1061, '2026-11-27T22:27:15', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/e7a2ad83-288a-4e4a-8009-b4c46db717fa', NULL, NULL, NULL, N'::1'),
(1062, '2026-11-27T22:27:54', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1063, '2026-11-27T22:27:54', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/ccb13e54-64c5-42f3-9bf1-47a644ff7bcd', NULL, 2003, N'admin@admin.com', N'::1'),
(1064, '2026-11-27T22:28:55', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1016 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1065, '2026-11-27T22:28:55', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/c04f3f0f-d9ff-4777-987a-5d0a176e4605', NULL, NULL, NULL, N'::1'),
(1066, '2026-11-27T23:56:17', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1067, '2026-11-27T23:56:18', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/af58edaa-73e7-45f6-828b-648f01485a2a', NULL, 2003, N'admin@admin.com', N'::1'),
(1068, '2026-11-27T23:56:27', N'SUCCESS', N'Iyzico', N'SendAsync', N'Iyzico başlatma başarılı. OrderId: 1017 | Token: 27c3f53e-3712-42e8-9a58-15765d427899', NULL, 2003, N'admin@admin.com', N'::1'),
(1069, '2026-11-27T23:56:47', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1017 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1070, '2026-11-27T23:56:48', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/85aa5dba-f227-4033-8c56-0be1a291d83c', NULL, NULL, NULL, N'::1'),
(1071, '2026-11-29T10:13:57', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1072, '2026-11-29T10:13:58', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/1df4ed38-ce4c-4f85-8f46-28d1ca01e143', NULL, 2003, N'admin@admin.com', N'::1'),
(1073, '2026-11-29T10:23:35', N'SUCCESS', N'Iyzico', N'SendAsync', N'Iyzico başlatma başarılı. OrderId: 1018 | Token: 46cf5ce4-292a-4634-9b1c-26673acc6630', NULL, 2003, N'admin@admin.com', N'::1'),
(1074, '2026-11-29T10:28:28', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1075, '2026-11-29T10:28:28', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/796173cd-4674-43df-be73-8fe3c0a25ae8', NULL, 2003, N'admin@admin.com', N'::1'),
(1076, '2026-11-29T10:29:38', N'ERROR', N'Iyzico', N'SendAsync', N'Iyzico E.Code: 9000 | E.Message: Şu anda işleminizi gerçekleştiremiyoruz. Detaylı bilgi için iyzico ile iletişime geçiniz | OrderId: 1019 | ', NULL, 2003, N'admin@admin.com', N'::1'),
(1077, '2026-11-29T11:10:43', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1078, '2026-11-29T11:10:44', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/ee974655-613c-4393-9b48-1e122e9c3f45', NULL, 2003, N'admin@admin.com', N'::1'),
(1079, '2026-11-29T11:11:04', N'ERROR', N'Iyzico', N'StartAsync', N'E.Code: 9000 | E.Message: Şu anda işleminizi gerçekleştiremiyoruz. Detaylı bilgi için iyzico ile iletişime geçiniz | OrderId: 1020 | REQ: {"Price":"2.00","PaidPrice":"2.00","BasketId":"1020","PaymentGroup":"PRODUCT","PaymentSource":null,"Currency":"TRY","Buyer":{"Id":"U2003","Name":"Mehmet Can","Surname":"Gürel","IdentityNumber":"11111111111","Email":"admin@admin.com","GsmNumber":"+905444219402","RegistrationDate":null,"LastLoginDate":null,"RegistrationAddress":"Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36 Pendik","City":"İstanbul","Country":"Turkey","ZipCode":null,"Ip":"85.34.78.112"},"ShippingAddress":{"Address":"Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36 Pendik","ZipCode":null,"ContactName":"Mehmet Can Gürel","City":"İstanbul","Country":"Turkey"},"BillingAddress":{"Address":"Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36 Pendik","ZipCode":null,"ContactName":"Mehmet Can Gürel","City":"İstanbul","Country":"Turkey"},"BasketItems":[{"Id":"AB3","Price":"1.00","Name":"Kahve Fincanı","Category1":"Seramik","Category2":null,"ItemType":"PHYSICAL","SubMerchantKey":null,"SubMerchantPrice":null,"ChargedFromMerchant":false,"WithholdingTax":null},{"Id":"KARGO","Price":"1.00","Name":"Kargo","Category1":"Seramik","Category2":null,"ItemType":"PHYSICAL","SubMerchantKey":null,"SubMerchantPrice":null,"ChargedFromMerchant":false,"WithholdingTax":null}],"CallbackUrl":"https://localhost:7193/Payment/IyzicoCallback","GoBackUrl":null,"ForceThreeDS":null,"CardUserKey":null,"PosOrderId":null,"EnabledInstallments":null,"Locale":"tr","ConversationId":"1020"} | RES: {"Token":null,"CheckoutFormContent":null,"TokenExpireTime":null,"PaymentPageUrl":null,"Signature":null,"Status":"failure","StatusCode":200,"ErrorCode":"9000","ErrorMessage":"Şu anda işleminizi gerçekleştiremiyoruz. Detaylı bilgi için iyzico ile iletişime geçiniz","ErrorGroup":null,"ConversationId":"1020","SystemTime":1795939864737,"Locale":"tr"}', NULL, 2003, N'admin@admin.com', N'::1'),
(1080, '2026-11-29T12:02:07', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1081, '2026-11-29T12:02:08', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/b0fe3932-ec28-4f97-b6fb-e1ad40fbf87c', NULL, 2003, N'admin@admin.com', N'::1'),
(1082, '2026-11-29T12:02:23', N'SUCCESS', N'Iyzico', N'StartAsync', N'Iyzico başlatma başarılı. OrderId: 1021 | Token: a52baf60-ce81-4778-ad8c-faa96fea44a6', NULL, 2003, N'admin@admin.com', N'::1'),
(1083, '2026-11-29T12:02:45', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1021 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1084, '2026-11-29T12:02:46', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/be2ecc86-60d2-4c36-88ad-65fdffa8804b', NULL, NULL, NULL, N'::1'),
(1085, '2026-11-29T16:52:03', N'INFO', N'Admin', N'ShippingSettings', N'Kargo ücreti güncellendi: TL 1.00 -> 150.00', NULL, 2003, N'admin@admin.com', N'::1'),
(1086, '2026-11-29T16:52:11', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1087, '2026-11-29T16:52:12', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/3205ea83-4b22-4b7b-94a1-d750e4ef4d93', NULL, 2003, N'admin@admin.com', N'::1'),
(1088, '2026-11-29T16:52:32', N'INFO', N'Admin', N'ShippingSettings', N'Kargo ücreti güncellendi: EUR (yeni) -> 41.00', NULL, 2003, N'admin@admin.com', N'::1'),
(1089, '2026-11-29T16:52:42', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1090, '2026-11-29T16:52:42', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/968d7aa2-d8f6-446b-8c72-d0369c7062fb', NULL, 2003, N'admin@admin.com', N'::1'),
(1091, '2026-11-29T16:53:43', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1092, '2026-11-29T16:53:43', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/2d4a250c-59dd-4514-aab3-2a2212395f36', NULL, 2003, N'admin@admin.com', N'::1'),
(1093, '2026-11-29T16:53:51', N'SUCCESS', N'Iyzico', N'StartAsync', N'Iyzico başlatma başarılı. OrderId: 1022 | Token: 67adc3a5-1108-4743-bc72-094ea55df750', NULL, 2003, N'admin@admin.com', N'::1'),
(1094, '2026-11-29T16:54:06', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1022 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1095, '2026-11-29T16:54:07', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/b778eb60-9bc6-4840-9b38-4bd45227675c', NULL, NULL, NULL, N'::1'),
(1096, '2026-11-29T16:55:31', N'INFO', N'Admin', N'ShippingSettings', N'Kargo ücreti güncellendi: TL 150.00 -> 14.00', NULL, 2003, N'admin@admin.com', N'::1'),
(1097, '2026-11-29T16:55:37', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1098, '2026-11-29T16:55:37', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/3ba67be9-66c0-4859-add1-094497f212ba', NULL, 2003, N'admin@admin.com', N'::1'),
(1099, '2026-11-29T17:29:23', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1100, '2026-11-29T17:29:24', N'SUCCESS', N'Notification', N'SendToAdmin', N'Bildirim gönderildi. Token: emSXmeN_6PfGLe3ur4Ja.projects/dibuceramic-notifications/messages/e752136b-2475-42d6-beea-c57fe1a70ee7', NULL, 2003, N'admin@admin.com', N'::1'),
(1101, '2026-12-02T10:45:07', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Mehmet Can  Gürel sepetine Kahve Fincanı ekledi.', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1102, '2026-12-02T10:45:07', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1103, '2026-12-02T11:03:25', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Misafir sepetine Kahve Fincanı ekledi.', NULL, NULL, NULL, N'::1'),
(1104, '2026-12-02T11:03:25', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, NULL, NULL, N'::1'),
(1105, '2026-12-02T13:20:13', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Misafir sepetine Kahve Fincanı ekledi.', NULL, NULL, NULL, N'::1'),
(1106, '2026-12-02T13:20:13', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, NULL, NULL, N'::1'),
(1107, '2026-12-02T17:54:59', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Mehmet Can  Gürel sepetine Kahve Fincanı ekledi.', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1108, '2026-12-02T17:54:59', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1109, '2026-12-02T18:00:42', N'SUCCESS', N'Iyzico', N'StartAsync', N'Iyzico başlatma başarılı. OrderId: 1023 | Token: 580560aa-4e71-40a4-b5f9-2e8304953d27', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1110, '2026-12-02T18:13:18', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Mehmet Can  Gürel sepetine Kahve Fincanı ekledi.', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1111, '2026-12-02T18:13:18', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1112, '2026-12-02T18:13:55', N'SUCCESS', N'Iyzico', N'StartAsync', N'Iyzico başlatma başarılı. OrderId: 1024 | Token: 2d1d5b2a-7b86-4116-bb80-4dbff99c4152', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1113, '2026-12-02T18:15:32', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Mehmet Can  Gürel sepetine Kahve Fincanı ekledi.', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1114, '2026-12-02T18:15:32', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1115, '2026-12-02T18:19:56', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Mehmet Can  Gürel sepetine Kahve Fincanı ekledi.', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1116, '2026-12-02T18:19:56', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1117, '2026-12-02T18:20:29', N'SUCCESS', N'Iyzico', N'StartAsync', N'Iyzico başlatma başarılı. OrderId: 1025 | Token: 207aaf67-9f33-4fe5-b9e7-5b1221252548', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1118, '2026-12-02T18:25:19', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Mehmet Can  Gürel sepetine Kahve Fincanı ekledi.', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1119, '2026-12-02T18:25:19', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1'),
(1120, '2026-12-03T08:45:20', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1121, '2026-12-03T08:45:20', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, 2003, N'admin@admin.com', N'::1'),
(1122, '2026-12-03T08:45:39', N'SUCCESS', N'Iyzico', N'StartAsync', N'Iyzico başlatma başarılı. OrderId: 1026 | Token: e3b894d7-c144-4cb4-a941-30e0942cf98b', NULL, 2003, N'admin@admin.com', N'::1'),
(1123, '2026-12-03T08:48:24', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:💳 Kartla Ödeme Alındı body:#1026 nolu sipariş için kartla ödeme alındı.', NULL, NULL, NULL, N'::1'),
(1124, '2026-12-03T08:48:24', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, NULL, NULL, N'::1'),
(1125, '2026-12-03T08:48:51', N'SUCCESS', N'Notification', N'SendToAdmin', N'SendToAdmin çalıştı. title:🧺 Sepete Eklendi body:Can Gürel sepetine Kahve Fincanı ekledi.', NULL, 2003, N'admin@admin.com', N'::1'),
(1126, '2026-12-03T08:48:51', N'ERROR', N'Notification', N'SendToAdmin', N'FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: emSXmeN_6PfGLe3ur4Ja', NULL, 2003, N'admin@admin.com', N'::1'),
(1127, '2026-12-03T12:11:20', N'SUCCESS', N'Iyzico', N'StartAsync', N'Iyzico başlatma başarılı. OrderId: 1027 | Token: 50188a8d-ca77-42cb-8576-01e9f7bfb4d6', NULL, 7023, N'mehmetcangurel@gmail.com', N'::1')
GO
SET IDENTITY_INSERT [dbo].[AppLogs] OFF

-- ===============================
-- dbo.Cart
-- ===============================

IF OBJECT_ID('dbo.Cart', 'U') IS NOT NULL
    DROP TABLE [dbo].[Cart]
GO
CREATE TABLE [dbo].[Cart] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [ProductId] int NOT NULL,
   [ProductCode] nvarchar(50) NOT NULL,
   [ProductName] nvarchar(255) NOT NULL,
   [UnitPrice] decimal(9,2) NOT NULL,
   [Quantity] int NOT NULL,
   [TotalAmount] decimal(9,2) NOT NULL,
   [UserId] int NULL,
   [InsertDate] datetime NOT NULL,
   [UpdateDate] datetime NULL,
   [IsActive] bit NOT NULL,
   [cart_id_token] nvarchar(200) NULL,
   [CurrencyCode] nvarchar(10) NOT NULL
)
GO

ALTER TABLE [dbo].[Cart]
ADD CONSTRAINT [PK_Cart]
PRIMARY KEY CLUSTERED ([Id])
GO

-- ===============================
-- dbo.Category
-- ===============================

IF OBJECT_ID('dbo.Category', 'U') IS NOT NULL
    DROP TABLE [dbo].[Category]
GO
CREATE TABLE [dbo].[Category] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [Name] nvarchar(50) NOT NULL,
   [IsActive] bit NOT NULL
)
GO

ALTER TABLE [dbo].[Category]
ADD CONSTRAINT [PK__Category__3214EC072C50CF94]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[Category] ON
INSERT INTO [dbo].[Category] ([Id], [Name], [IsActive])
VALUES
(6, N'Bardaklar', 1),
(7, N'Fincanlar', 1),
(8, N'Kupalar', 1),
(9, N'Sunumluklar', 1),
(10, N'Tabaklar', 1)
GO
SET IDENTITY_INSERT [dbo].[Category] OFF

-- ===============================
-- dbo.Currency
-- ===============================

IF OBJECT_ID('dbo.Currency', 'U') IS NOT NULL
    DROP TABLE [dbo].[Currency]
GO
CREATE TABLE [dbo].[Currency] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [Code] nvarchar(10) NOT NULL,
   [Name] nvarchar(50) NOT NULL,
   [Symbol] nvarchar(10) NOT NULL,
   [IsDefault] bit NOT NULL,
   [IsActive] bit NOT NULL
)
GO

ALTER TABLE [dbo].[Currency]
ADD CONSTRAINT [PK_Currency]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[Currency] ON
INSERT INTO [dbo].[Currency] ([Id], [Code], [Name], [Symbol], [IsDefault], [IsActive])
VALUES
(1, N'TL', N'Türk Lirası', N'₺', 1, 1),
(2, N'USD', N'Amerikan Doları', N'$', 0, 0),
(3, N'EUR', N'Euro', N'€', 0, 0)
GO
SET IDENTITY_INSERT [dbo].[Currency] OFF

-- ===============================
-- dbo.OrderAddress
-- ===============================

IF OBJECT_ID('dbo.OrderAddress', 'U') IS NOT NULL
    DROP TABLE [dbo].[OrderAddress]
GO
CREATE TABLE [dbo].[OrderAddress] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [OrderHeaderId] int NOT NULL,
   [UserId] int NOT NULL,
   [Ad] nvarchar(100) NULL,
   [Soyad] nvarchar(100) NULL,
   [Telefon] nvarchar(100) NULL,
   [Il] nvarchar(50) NULL,
   [Ilce] nvarchar(100) NULL,
   [Mahalle] nvarchar(100) NULL,
   [Adres] nvarchar(MAX) NULL,
   [Baslik] nvarchar(40) NULL,
   [IsDefault] bit NULL
)
GO

ALTER TABLE [dbo].[OrderAddress]
ADD CONSTRAINT [PK_OrderAddress]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[OrderAddress] ON
INSERT INTO [dbo].[OrderAddress] ([Id], [OrderHeaderId], [UserId], [Ad], [Soyad], [Telefon], [Il], [Ilce], [Mahalle], [Adres], [Baslik], [IsDefault])
VALUES
(1, 1, 2004, N'xc', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'sdsdds', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sdsdds', 1),
(2, 1, 7023, N'ad', N'ads', N'ad', N'as', N'asa', N'a', N'da', N'as', 1),
(3, 2, 7023, N'ad', N'ads', N'ad', N'as', N'asa', N'a', N'da', N'as', 1),
(1003, 1002, 7023, N'ad', N'ads', N'ad', N'as', N'asa', N'a', N'da', N'as', 1),
(1004, 1003, 7023, N'Hilmi', N'Yavuz', N'654654', N'Abc', N'bbnn', N'sadsa', N'ssdds hme hme hem heme', N'14521', 0),
(1005, 1004, 2003, N'asas', N'as', N'as', N'sa', N'a', N'a', N'sa', N's', 0),
(1006, 1005, 2003, N'asas', N'as', N'as', N'sa', N'a', N'a', N'sa', N's', 0),
(1007, 1006, 2003, N'asas', N'as', N'as', N'sa', N'a', N'a', N'sa', N's', 0),
(1008, 1007, 2004, N'xc', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'sdsdds', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sdsdds', 1),
(1009, 1008, 2004, N'xc', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'sdsdds', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sdsdds', 1),
(1010, 1009, 2004, N'xc', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'sdsdds', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sdsdds', 1),
(1011, 1010, 2003, N'asas', N'as', N'as', N'Bitlis', N'Adilcevaz', N'Menderes', N'sadssdds', N's', 0),
(1012, 1011, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1013, 1012, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1014, 1013, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1015, 1014, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1016, 1015, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1017, 1016, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1018, 1017, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1019, 1018, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1020, 1019, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1021, 1020, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1022, 1021, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1023, 1022, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1024, 1023, 7023, N'Meh', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'Göçbeyli', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sss', 0),
(1025, 1024, 7023, N'Meh', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'Göçbeyli', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sss', 0),
(1026, 1025, 7023, N'Meh', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'Göçbeyli', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sss', 0),
(1027, 1026, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(1028, 1027, 7023, N'Meh', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'Göçbeyli', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sss', 0)
GO
SET IDENTITY_INSERT [dbo].[OrderAddress] OFF

-- ===============================
-- dbo.OrderDetail
-- ===============================

IF OBJECT_ID('dbo.OrderDetail', 'U') IS NOT NULL
    DROP TABLE [dbo].[OrderDetail]
GO
CREATE TABLE [dbo].[OrderDetail] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [OrderId] int NOT NULL,
   [ProductId] int NOT NULL,
   [ProductCode] nvarchar(50) NULL,
   [ProductName] nvarchar(255) NULL,
   [ProductDesc] nvarchar(MAX) NULL,
   [UnitPrice] decimal(9,2) NOT NULL,
   [Quantity] int NOT NULL,
   [LineTotal] decimal(9,2) NOT NULL,
   [DisplayNo] int NOT NULL
)
GO

ALTER TABLE [dbo].[OrderDetail]
ADD CONSTRAINT [PK__OrderDet__3214EC07BCF1795B]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[OrderDetail] ON
INSERT INTO [dbo].[OrderDetail] ([Id], [OrderId], [ProductId], [ProductCode], [ProductName], [ProductDesc], [UnitPrice], [Quantity], [LineTotal], [DisplayNo])
VALUES
(1, 1, 3029, N'PK01', N'P kulp  köpek desenli fincan', N'<p><br></p>', 850.00, 1, 850.00, 1),
(2, 1, 3029, N'PK01', N'P kulp  köpek desenli fincan', N'<p><br></p>', 850.00, 8, 6800.00, 1),
(3, 1, 3028, N'TM01', N'Travel Mug', N'<p><br></p>', 750.00, 5, 3750.00, 2),
(4, 1, 3030, N'PK02', N'P kulp  düz fincan', N'<p><br></p>', 850.00, 5, 4250.00, 3),
(5, 1, 3031, N'KY01', N'Kulpsuz sandal fincan (2''li set)', N'<p><br></p>', 400.00, 9, 3600.00, 4),
(6, 2, 3029, N'PK01', N'P kulp  köpek desenli fincan', N'<p><br></p>', 850.00, 1, 850.00, 1),
(1006, 1002, 3029, N'PK01', N'P kulp  köpek desenli fincan', N'<p><br></p>', 850.00, 2, 1700.00, 1),
(1007, 1003, 3030, N'PK02', N'P kulp  düz fincan', N'<p><br></p>', 850.00, 1, 850.00, 1),
(1008, 1004, 3031, N'KY01', N'Kulpsuz sandal fincan (2''li set)', N'<p><br></p>', 400.00, 1, 400.00, 1),
(1009, 1004, 3029, N'PK01', N'P kulp  köpek desenli fincan', N'<p><br></p>', 850.00, 1, 850.00, 2),
(1010, 1005, 3039, N'da', N'asd', N'<p>s</p>', 122.00, 1, 122.00, 1),
(1011, 1006, 3033, N'AB2', N'Hayal Dünyası', N'<p><br></p>', 850.00, 1, 850.00, 1),
(1012, 1007, 3033, N'AB2', N'Hayal Dünyası', N'<p><br></p>', 850.00, 1, 850.00, 1),
(1013, 1008, 3033, N'AB2', N'Hayal Dünyası', N'<p><br></p>', 850.00, 2, 1700.00, 1),
(1014, 1009, 3033, N'AB2', N'Hayal Dünyası', N'<p><br></p>', 850.00, 1, 850.00, 1),
(1015, 1010, 3034, N'AB3', N'Yeniden Kahve', N'<p><br></p>', 5.00, 1, 5.00, 1),
(1016, 1011, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1),
(1017, 1012, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1),
(1018, 1013, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1),
(1019, 1014, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1),
(1020, 1015, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1),
(1021, 1016, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1),
(1022, 1017, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1),
(1023, 1018, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 3, 3.00, 1),
(1024, 1019, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 4, 4.00, 1),
(1025, 1020, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1),
(1026, 1021, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 4, 4.00, 1),
(1027, 1022, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 3, 3.00, 1),
(1028, 1023, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 3, 3.00, 1),
(1029, 1024, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1),
(1030, 1025, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 2, 2.00, 1),
(1031, 1026, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 13, 13.00, 1),
(1032, 1027, 3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1.00, 1)
GO
SET IDENTITY_INSERT [dbo].[OrderDetail] OFF

-- ===============================
-- dbo.OrderHeader
-- ===============================

IF OBJECT_ID('dbo.OrderHeader', 'U') IS NOT NULL
    DROP TABLE [dbo].[OrderHeader]
GO
CREATE TABLE [dbo].[OrderHeader] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [UserId] int NOT NULL,
   [AddressId] int NOT NULL,
   [OrderDate] datetime NOT NULL,
   [CargoAmount] decimal(9,2) NOT NULL,
   [CurrencyCode] nvarchar(10) NULL,
   [KargoSirketi] nvarchar(50) NULL,
   [KargoyaVerilmeTarihi] datetime NULL,
   [KargoTakipNo] nvarchar(250) NULL
)
GO

ALTER TABLE [dbo].[OrderHeader]
ADD CONSTRAINT [PK__OrderHea__3214EC07E278841D]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[OrderHeader] ON
INSERT INTO [dbo].[OrderHeader] ([Id], [UserId], [AddressId], [OrderDate], [CargoAmount], [CurrencyCode], [KargoSirketi], [KargoyaVerilmeTarihi], [KargoTakipNo])
VALUES
(1, 7023, 1018, '2026-05-02T20:46:04', 50.00, N'TL', NULL, NULL, NULL),
(2, 7023, 1018, '2026-05-03T00:40:21', 50.00, N'TL', NULL, NULL, NULL),
(1002, 7023, 1018, '2026-05-03T16:51:10', 50.00, N'TL', NULL, NULL, NULL),
(1003, 7023, 1021, '2026-05-03T17:37:10', 50.00, N'TL', NULL, NULL, NULL),
(1004, 2003, 3, '2026-05-17T00:43:57', 50.00, N'TL', NULL, NULL, NULL),
(1005, 2003, 3, '2026-05-19T22:02:03', 50.00, N'TL', NULL, NULL, NULL),
(1006, 2003, 3, '2026-05-19T22:35:39', 50.00, N'TL', NULL, NULL, NULL),
(1007, 2004, 1017, '2026-11-27T21:23:50', 190.00, N'TL', NULL, NULL, NULL),
(1008, 2004, 1017, '2026-11-27T21:30:28', 190.00, N'TL', NULL, NULL, NULL),
(1009, 2004, 1017, '2026-11-27T21:34:40', 190.00, N'TL', NULL, NULL, NULL),
(1010, 2003, 3, '2026-11-27T22:03:54', 1.00, N'TL', NULL, NULL, NULL),
(1011, 2003, 1, '2026-11-27T22:12:50', 1.00, N'TL', NULL, NULL, NULL),
(1012, 2003, 1, '2026-11-27T22:14:50', 1.00, N'TL', NULL, NULL, NULL),
(1013, 2003, 1, '2026-11-27T22:17:55', 1.00, N'TL', NULL, NULL, NULL),
(1014, 2003, 1, '2026-11-27T22:21:35', 1.00, N'TL', NULL, NULL, NULL),
(1015, 2003, 1, '2026-11-27T22:26:45', 1.00, N'TL', NULL, NULL, NULL),
(1016, 2003, 1, '2026-11-27T22:28:05', 1.00, N'TL', NULL, NULL, NULL),
(1017, 2003, 1, '2026-11-27T23:56:26', 1.00, N'TL', NULL, NULL, NULL),
(1018, 2003, 1, '2026-11-29T10:14:12', 1.00, N'TL', NULL, NULL, NULL),
(1019, 2003, 1, '2026-11-29T10:28:44', 1.00, N'TL', NULL, NULL, NULL),
(1020, 2003, 1, '2026-11-29T11:11:04', 1.00, N'TL', NULL, NULL, NULL),
(1021, 2003, 1, '2026-11-29T12:02:22', 1.00, N'TL', NULL, NULL, NULL),
(1022, 2003, 1, '2026-11-29T16:53:50', 150.00, N'TL', NULL, NULL, NULL),
(1023, 7023, 1018, '2026-12-02T18:00:38', 14.00, N'TL', NULL, NULL, NULL),
(1024, 7023, 1018, '2026-12-02T18:13:46', 14.00, N'TL', NULL, NULL, NULL),
(1025, 7023, 1018, '2026-12-02T18:20:27', 14.00, N'TL', NULL, NULL, NULL),
(1026, 2003, 1, '2026-12-03T08:45:37', 14.00, N'TL', NULL, NULL, NULL),
(1027, 7023, 1018, '2026-12-03T12:11:18', 14.00, N'TL', NULL, NULL, NULL)
GO
SET IDENTITY_INSERT [dbo].[OrderHeader] OFF

-- ===============================
-- dbo.OrderPayment
-- ===============================

IF OBJECT_ID('dbo.OrderPayment', 'U') IS NOT NULL
    DROP TABLE [dbo].[OrderPayment]
GO
CREATE TABLE [dbo].[OrderPayment] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [OrderId] int NOT NULL,
   [Provider] nvarchar(20) NOT NULL,
   [Token] nvarchar(100) NOT NULL,
   [Price] decimal(9,2) NOT NULL,
   [CurrencyCode] nvarchar(10) NULL,
   [Status] nvarchar(20) NOT NULL,
   [ProviderPaymentId] nvarchar(50) NULL,
   [PaidPrice] decimal(18,2) NULL,
   [ErrorCode] nvarchar(50) NULL,
   [ErrorMessage] nvarchar(500) NULL,
   [CreatedAt] datetime NOT NULL,
   [CompletedAt] datetime NULL
)
GO

ALTER TABLE [dbo].[OrderPayment]
ADD CONSTRAINT [PK_OrderPayment]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[OrderPayment] ON
INSERT INTO [dbo].[OrderPayment] ([Id], [OrderId], [Provider], [Token], [Price], [CurrencyCode], [Status], [ProviderPaymentId], [PaidPrice], [ErrorCode], [ErrorMessage], [CreatedAt], [CompletedAt])
VALUES
(2, 1008, N'iyzico', N'e05686cc-5436-40ad-8a4e-9596012a3d1c', 1890.00, N'TL', N'Success', N'39169076', 1890.00, NULL, NULL, '2026-11-27T21:30:29', '2026-11-27T21:32:52'),
(3, 1010, N'iyzico', N'ee89a8c1-e668-48e8-9cfa-afeca449eb6d', 6.00, N'TL', N'Success', N'39169237', 6.00, NULL, NULL, '2026-11-27T22:03:55', '2026-11-27T22:05:11'),
(4, 1011, N'iyzico', N'e2f1cd3e-7d97-4ddf-a189-3f6a375c9e22', 2.00, N'TL', N'Success', N'39169271', 2.00, NULL, NULL, '2026-11-27T22:12:51', '2026-11-27T22:14:03'),
(5, 1012, N'iyzico', N'015dbae7-80f8-468c-8143-0351964bf6e2', 2.00, N'TL', N'Success', N'39169280', 2.00, NULL, NULL, '2026-11-27T22:14:50', '2026-11-27T22:15:30'),
(6, 1015, N'iyzico', N'a711f0bd-fa80-47a3-a81e-f119830ce608', 2.00, N'TL', N'Success', N'39169336', 2.00, NULL, NULL, '2026-11-27T22:26:52', '2026-11-27T22:27:14'),
(7, 1016, N'iyzico', N'19eef295-ed21-4f91-ac64-412c8c7f1108', 2.00, N'TL', N'Success', N'39169337', 2.00, NULL, NULL, '2026-11-27T22:28:20', '2026-11-27T22:28:54'),
(8, 1017, N'iyzico', N'27c3f53e-3712-42e8-9a58-15765d427899', 2.00, N'TL', N'Success', N'39169907', 2.00, NULL, NULL, '2026-11-27T23:56:27', '2026-11-27T23:56:47'),
(9, 1018, N'iyzico', N'46cf5ce4-292a-4634-9b1c-26673acc6630', 4.00, N'TL', N'Initiated', NULL, NULL, NULL, NULL, '2026-11-29T10:23:35', NULL),
(10, 1021, N'iyzico', N'a52baf60-ce81-4778-ad8c-faa96fea44a6', 5.00, N'TL', N'Success', N'39182728', 5.00, NULL, NULL, '2026-11-29T12:02:23', '2026-11-29T12:02:45'),
(11, 1022, N'iyzico', N'67adc3a5-1108-4743-bc72-094ea55df750', 153.00, N'TL', N'Success', N'39184445', 153.00, NULL, NULL, '2026-11-29T16:53:51', '2026-11-29T16:54:06'),
(14, 1025, N'Iyzico', N'207aaf67-9f33-4fe5-b9e7-5b1221252548', 16.00, N'TL', N'Initiated', NULL, NULL, NULL, NULL, '2026-12-02T18:20:29', NULL),
(15, 1026, N'Iyzico', N'e3b894d7-c144-4cb4-a941-30e0942cf98b', 27.00, N'TL', N'Success', N'39234073', 27.00, NULL, NULL, '2026-12-03T08:45:39', '2026-12-03T08:48:24'),
(16, 1027, N'Iyzico', N'50188a8d-ca77-42cb-8576-01e9f7bfb4d6', 15.00, N'TL', N'Initiated', NULL, NULL, NULL, NULL, '2026-12-03T12:11:20', NULL)
GO
SET IDENTITY_INSERT [dbo].[OrderPayment] OFF

-- ===============================
-- dbo.OrderStatus
-- ===============================

IF OBJECT_ID('dbo.OrderStatus', 'U') IS NOT NULL
    DROP TABLE [dbo].[OrderStatus]
GO
CREATE TABLE [dbo].[OrderStatus] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [OrderId] int NOT NULL,
   [StatusCode] int NOT NULL,
   [IslemTarihi] datetime NOT NULL,
   [IslemUserid] int NOT NULL,
   [Iptal] bit NOT NULL,
   [IptalTarihi] datetime NULL,
   [IptalUserid] int NULL
)
GO

ALTER TABLE [dbo].[OrderStatus]
ADD CONSTRAINT [PK_OrderStstus]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[OrderStatus] ON
INSERT INTO [dbo].[OrderStatus] ([Id], [OrderId], [StatusCode], [IslemTarihi], [IslemUserid], [Iptal], [IptalTarihi], [IptalUserid])
VALUES
(1, 1, 10, '2026-04-14T10:04:53', 2004, 0, NULL, NULL),
(2, 1, 20, '2026-04-14T10:04:54', 2004, 0, NULL, NULL),
(3, 1, 10, '2026-05-02T20:46:04', 7023, 0, NULL, NULL),
(4, 1, 20, '2026-05-02T20:46:05', 7023, 0, NULL, NULL),
(5, 2, 10, '2026-05-03T00:40:21', 7023, 0, NULL, NULL),
(6, 2, 20, '2026-05-03T00:40:22', 7023, 0, NULL, NULL),
(1005, 1002, 10, '2026-05-03T16:51:10', 7023, 0, NULL, NULL),
(1006, 1002, 20, '2026-05-03T16:51:11', 7023, 0, NULL, NULL),
(1007, 1003, 10, '2026-05-03T17:37:10', 7023, 0, NULL, NULL),
(1008, 1003, 20, '2026-05-03T17:37:11', 7023, 0, NULL, NULL),
(1009, 1004, 10, '2026-05-17T00:43:57', 2003, 0, NULL, NULL),
(1010, 1004, 20, '2026-05-17T00:43:58', 2003, 0, NULL, NULL),
(1011, 1005, 10, '2026-05-19T22:02:03', 2003, 0, NULL, NULL),
(1012, 1005, 20, '2026-05-19T22:02:04', 2003, 0, NULL, NULL),
(1013, 1006, 10, '2026-05-19T22:35:39', 2003, 0, NULL, NULL),
(1014, 1006, 20, '2026-05-19T22:35:40', 2003, 0, NULL, NULL),
(1015, 1007, 10, '2026-11-27T21:23:50', 2004, 0, NULL, NULL),
(1016, 1007, 20, '2026-11-27T21:23:51', 2004, 0, NULL, NULL),
(1017, 1008, 10, '2026-11-27T21:30:28', 2004, 0, NULL, NULL),
(1018, 1008, 20, '2026-11-27T21:30:29', 2004, 0, NULL, NULL),
(1019, 1008, 30, '2026-11-27T21:32:52', 2004, 0, NULL, NULL),
(1020, 1009, 10, '2026-11-27T21:34:40', 2004, 0, NULL, NULL),
(1021, 1009, 20, '2026-11-27T21:34:41', 2004, 0, NULL, NULL),
(1022, 1009, 80, '2026-11-27T21:41:26', 2004, 0, NULL, NULL),
(1023, 1010, 10, '2026-11-27T22:03:54', 2003, 0, NULL, NULL),
(1024, 1010, 20, '2026-11-27T22:03:55', 2003, 0, NULL, NULL),
(1025, 1010, 30, '2026-11-27T22:05:11', 2003, 0, NULL, NULL),
(1026, 1011, 10, '2026-11-27T22:12:50', 2003, 0, NULL, NULL),
(1027, 1011, 20, '2026-11-27T22:12:51', 2003, 0, NULL, NULL),
(1028, 1011, 30, '2026-11-27T22:14:03', 2003, 0, NULL, NULL),
(1029, 1012, 10, '2026-11-27T22:14:50', 2003, 0, NULL, NULL),
(1030, 1012, 20, '2026-11-27T22:14:51', 2003, 0, NULL, NULL),
(1031, 1012, 30, '2026-11-27T22:15:30', 2003, 0, NULL, NULL),
(1032, 1013, 10, '2026-11-27T22:17:55', 2003, 0, NULL, NULL),
(1033, 1013, 20, '2026-11-27T22:17:56', 2003, 0, NULL, NULL),
(1034, 1014, 10, '2026-11-27T22:21:35', 2003, 0, NULL, NULL),
(1035, 1014, 20, '2026-11-27T22:21:36', 2003, 0, NULL, NULL),
(1036, 1015, 10, '2026-11-27T22:26:45', 2003, 0, NULL, NULL),
(1037, 1015, 20, '2026-11-27T22:26:46', 2003, 0, NULL, NULL),
(1038, 1015, 30, '2026-11-27T22:27:14', 2003, 0, NULL, NULL),
(1039, 1016, 10, '2026-11-27T22:28:05', 2003, 0, NULL, NULL),
(1040, 1016, 20, '2026-11-27T22:28:06', 2003, 0, NULL, NULL),
(1041, 1016, 30, '2026-11-27T22:28:55', 2003, 0, NULL, NULL),
(1042, 1017, 10, '2026-11-27T23:56:26', 2003, 0, NULL, NULL),
(1043, 1017, 20, '2026-11-27T23:56:27', 2003, 0, NULL, NULL),
(1044, 1017, 30, '2026-11-27T23:56:47', 2003, 0, NULL, NULL),
(1045, 1018, 10, '2026-11-29T10:14:13', 2003, 0, NULL, NULL),
(1046, 1018, 20, '2026-11-29T10:14:14', 2003, 0, NULL, NULL),
(1047, 1019, 10, '2026-11-29T10:28:44', 2003, 0, NULL, NULL),
(1048, 1019, 20, '2026-11-29T10:28:45', 2003, 0, NULL, NULL),
(1049, 1020, 10, '2026-11-29T11:11:04', 2003, 0, NULL, NULL),
(1050, 1020, 20, '2026-11-29T11:11:05', 2003, 0, NULL, NULL),
(1051, 1021, 10, '2026-11-29T12:02:22', 2003, 0, NULL, NULL),
(1052, 1021, 20, '2026-11-29T12:02:23', 2003, 0, NULL, NULL),
(1053, 1021, 30, '2026-11-29T12:02:45', 2003, 0, NULL, NULL),
(1054, 1022, 10, '2026-11-29T16:53:50', 2003, 0, NULL, NULL),
(1055, 1022, 20, '2026-11-29T16:53:51', 2003, 0, NULL, NULL),
(1056, 1022, 30, '2026-11-29T16:54:06', 2003, 0, NULL, NULL),
(1057, 1023, 10, '2026-12-02T18:00:38', 7023, 0, NULL, NULL),
(1058, 1023, 20, '2026-12-02T18:00:39', 7023, 0, NULL, NULL),
(1059, 1024, 10, '2026-12-02T18:13:46', 7023, 0, NULL, NULL),
(1060, 1024, 20, '2026-12-02T18:13:47', 7023, 0, NULL, NULL),
(1061, 1025, 10, '2026-12-02T18:20:27', 7023, 0, NULL, NULL),
(1062, 1025, 20, '2026-12-02T18:20:28', 7023, 0, NULL, NULL),
(1063, 1026, 10, '2026-12-03T08:45:37', 2003, 0, NULL, NULL),
(1064, 1026, 20, '2026-12-03T08:45:38', 2003, 0, NULL, NULL),
(1065, 1026, 30, '2026-12-03T08:48:24', 2003, 0, NULL, NULL),
(1066, 1027, 10, '2026-12-03T12:11:18', 7023, 0, NULL, NULL),
(1067, 1027, 20, '2026-12-03T12:11:19', 7023, 0, NULL, NULL)
GO
SET IDENTITY_INSERT [dbo].[OrderStatus] OFF

-- ===============================
-- dbo.OrderStatusTransition
-- ===============================

IF OBJECT_ID('dbo.OrderStatusTransition', 'U') IS NOT NULL
    DROP TABLE [dbo].[OrderStatusTransition]
GO
CREATE TABLE [dbo].[OrderStatusTransition] (
   [CurrentStatus] int NULL,
   [NextStatus] int NULL
)
GO
INSERT INTO [dbo].[OrderStatusTransition] ([CurrentStatus], [NextStatus])
VALUES
(10, 10),
(10, 20),
(20, 20),
(20, 30),
(30, 30),
(30, 40),
(40, 40),
(40, 50),
(50, 50),
(50, 60),
(60, 60),
(60, 70),
(70, 70),
(80, 80)
GO

-- ===============================
-- dbo.Product
-- ===============================

IF OBJECT_ID('dbo.Product', 'U') IS NOT NULL
    DROP TABLE [dbo].[Product]
GO
CREATE TABLE [dbo].[Product] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [ProductCode] nvarchar(50) NOT NULL,
   [ProductName] nvarchar(255) NOT NULL,
   [ProductDesc] nvarchar(MAX) NULL,
   [UnitPrice] decimal(9,2) NOT NULL,
   [CurrencyId] int NOT NULL,
   [AvailableForSale] bit NOT NULL,
   [DisplayOrderNo] int NULL,
   [StockAmount] int NOT NULL
)
GO

ALTER TABLE [dbo].[Product]
ADD CONSTRAINT [PK_Product]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[Product] ON
INSERT INTO [dbo].[Product] ([Id], [ProductCode], [ProductName], [ProductDesc], [UnitPrice], [CurrencyId], [AvailableForSale], [DisplayOrderNo], [StockAmount])
VALUES
(3033, N'AB2', N'Hayal Dünyası', N'<p><br></p>', 850.00, 1, 1, 6, 150),
(3034, N'AB3', N'Kahve Fincanı', N'<p>Kahve Fincanı</p>', 1.00, 1, 1, 7, 150),
(3035, N'AB3', N'Benimle', N'<p><br></p>', 400.00, 1, 1, 8, 0),
(3036, N'AB7', N'Yine Gel', N'<p><br></p>', 500.00, 1, 1, 9, 0),
(3037, N'AB5', N'İşte o an', N'<p><br></p>', 860.00, 1, 1, 10, 0),
(3038, N'TM03', N'sd', N'<p>sd</p>', 154.00, 1, 1, 11, 0),
(3039, N'da', N'asd', N'<p>s</p>', 122.00, 1, 1, 12, 150),
(3040, N'mavi kalp', N'mavi kalpli kupa', N'<p>a</p>', 500.00, 1, 1, 13, 2),
(3041, N'sdds', N'dssd', N'<p>dsds</p>', 11.00, 1, 1, 14, 5)
GO
SET IDENTITY_INSERT [dbo].[Product] OFF

-- ===============================
-- dbo.ProductCategory
-- ===============================

IF OBJECT_ID('dbo.ProductCategory', 'U') IS NOT NULL
    DROP TABLE [dbo].[ProductCategory]
GO
CREATE TABLE [dbo].[ProductCategory] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [ProductId] int NOT NULL,
   [CategoryId] int NOT NULL
)
GO
SET IDENTITY_INSERT [dbo].[ProductCategory] ON
INSERT INTO [dbo].[ProductCategory] ([Id], [ProductId], [CategoryId])
VALUES
(4, 3038, 9),
(114, 3028, 7),
(100, 3032, 7),
(129, 3034, 6),
(130, 3034, 7),
(115, 3028, 8),
(116, 3028, 9),
(117, 3028, 10),
(101, 3029, 7),
(102, 3029, 9),
(98, 3030, 7),
(103, 3031, 6),
(119, 3040, 7),
(120, 3033, 6),
(121, 3033, 7),
(131, 3034, 8),
(132, 3034, 9),
(133, 3034, 10),
(122, 3039, 7),
(123, 3039, 10),
(134, 3041, 6)
GO
SET IDENTITY_INSERT [dbo].[ProductCategory] OFF

-- ===============================
-- dbo.ProductImage
-- ===============================

IF OBJECT_ID('dbo.ProductImage', 'U') IS NOT NULL
    DROP TABLE [dbo].[ProductImage]
GO
CREATE TABLE [dbo].[ProductImage] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [ProductId] int NOT NULL,
   [ImagePath] nvarchar(510) NOT NULL,
   [IsMain] bit NOT NULL,
   [DisplayOrder] int NOT NULL
)
GO

ALTER TABLE [dbo].[ProductImage]
ADD CONSTRAINT [PK__ProductI__3214EC07F21DBC9C]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[ProductImage] ON
INSERT INTO [dbo].[ProductImage] ([Id], [ProductId], [ImagePath], [IsMain], [DisplayOrder])
VALUES
(1077, 3033, N'/uploads/products/8de3a7bc5e2d4c939693fafb93dd17cc.webp', 0, 0),
(1078, 3033, N'/uploads/products/7002bc3f07d547e69f5497bf62dfe73c.webp', 0, 0),
(1079, 3033, N'/uploads/products/2293bf249d294df08d322132cb78ad8f.webp', 1, 0),
(1080, 3033, N'/uploads/products/0f373498607848a4bf9ca370b0bc50ef.webp', 0, 0),
(1081, 3033, N'/uploads/products/05599bafd1ff433984bf20224d1dc22d.webp', 0, 0),
(1082, 3033, N'/uploads/products/ba109630d8004324957f6a5cc810e9c4.webp', 0, 0),
(1083, 3034, N'/uploads/products/4d7f89c6aba54c3b90787e3bd30dccff.webp', 1, 0),
(1084, 3035, N'/uploads/products/f6482284e3044668ab9f7b17fcae7476.webp', 0, 0)
GO
SET IDENTITY_INSERT [dbo].[ProductImage] OFF

-- ===============================
-- dbo.Reason
-- ===============================

IF OBJECT_ID('dbo.Reason', 'U') IS NOT NULL
    DROP TABLE [dbo].[Reason]
GO
CREATE TABLE [dbo].[Reason] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [Reasondesc] nvarchar(100) NOT NULL,
   [IsActive] bit NOT NULL,
   [IsCustom] bit NULL
)
GO
SET IDENTITY_INSERT [dbo].[Reason] ON
INSERT INTO [dbo].[Reason] ([Id], [Reasondesc], [IsActive], [IsCustom])
VALUES
(1, N'Ürün hasarlı geldi', 1, 0),
(2, N'Yanlış ürün gönderildi', 1, 0),
(3, N'Beklentimi karşılamadı', 1, 0),
(4, N'Açıklamayla uyuşmuyor', 1, 0),
(5, N'Geç teslim edildi', 1, 0),
(6, N'Siparişi yanlış verdim', 1, 0),
(7, N'Sebep belirtmek istemiyorum', 1, 0),
(8, N'Diğer', 1, 1)
GO
SET IDENTITY_INSERT [dbo].[Reason] OFF

-- ===============================
-- dbo.ReturnDetail
-- ===============================

IF OBJECT_ID('dbo.ReturnDetail', 'U') IS NOT NULL
    DROP TABLE [dbo].[ReturnDetail]
GO
CREATE TABLE [dbo].[ReturnDetail] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [ReturnId] int NOT NULL,
   [OrderDetailId] int NOT NULL,
   [ProductId] int NOT NULL,
   [ReturnUnitPrice] decimal(9,2) NOT NULL,
   [ReturnQuantity] int NOT NULL,
   [ReturnLineTotal] decimal(9,2) NULL
)
GO

-- ===============================
-- dbo.ReturnHeader
-- ===============================

IF OBJECT_ID('dbo.ReturnHeader', 'U') IS NOT NULL
    DROP TABLE [dbo].[ReturnHeader]
GO
CREATE TABLE [dbo].[ReturnHeader] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [UserId] int NOT NULL,
   [ReturnRequestDate] datetime NOT NULL,
   [OrderId] int NOT NULL,
   [ReasonId] int NULL,
   [ReasonDesc] nvarchar(500) NULL,
   [BankName] nvarchar(100) NULL,
   [IBAN] nvarchar(50) NULL,
   [AccountHolderName] nvarchar(150) NULL,
   [ReturnCargoAmount] decimal(9,2) NULL,
   [IsFinalReturnForOrder] bit NULL
)
GO

-- ===============================
-- dbo.ReturnHeaderStatus
-- ===============================

IF OBJECT_ID('dbo.ReturnHeaderStatus', 'U') IS NOT NULL
    DROP TABLE [dbo].[ReturnHeaderStatus]
GO
CREATE TABLE [dbo].[ReturnHeaderStatus] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [OrderId] int NOT NULL,
   [ReturnHeaderId] int NOT NULL,
   [StatusForReturnCode] int NOT NULL,
   [IslemTarihi] datetime NOT NULL,
   [IslemUserid] int NOT NULL,
   [Iptal] bit NOT NULL,
   [IptalTarihi] datetime NULL,
   [IptalUserid] int NULL
)
GO

-- ===============================
-- dbo.Role
-- ===============================

IF OBJECT_ID('dbo.Role', 'U') IS NOT NULL
    DROP TABLE [dbo].[Role]
GO
CREATE TABLE [dbo].[Role] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [Name] nvarchar(50) NULL
)
GO

ALTER TABLE [dbo].[Role]
ADD CONSTRAINT [PK_Role]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[Role] ON
INSERT INTO [dbo].[Role] ([Id], [Name])
VALUES
(1, N'Admin'),
(2, N'Customer')
GO
SET IDENTITY_INSERT [dbo].[Role] OFF

-- ===============================
-- dbo.ShippingSetting
-- ===============================

IF OBJECT_ID('dbo.ShippingSetting', 'U') IS NOT NULL
    DROP TABLE [dbo].[ShippingSetting]
GO
CREATE TABLE [dbo].[ShippingSetting] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [CurrencyCode] nvarchar(10) NOT NULL,
   [CargoAmount] decimal(9,2) NOT NULL,
   [UpdatedAt] datetime NOT NULL,
   [UpdatedByUserId] int NULL
)
GO

ALTER TABLE [dbo].[ShippingSetting]
ADD CONSTRAINT [PK_ShippingSetting]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[ShippingSetting] ON
INSERT INTO [dbo].[ShippingSetting] ([Id], [CurrencyCode], [CargoAmount], [UpdatedAt], [UpdatedByUserId])
VALUES
(1, N'TL', 14.00, '2026-11-29T16:55:31', 2003),
(2, N'EUR', 41.00, '2026-11-29T16:52:32', 2003)
GO
SET IDENTITY_INSERT [dbo].[ShippingSetting] OFF

-- ===============================
-- dbo.Status
-- ===============================

IF OBJECT_ID('dbo.Status', 'U') IS NOT NULL
    DROP TABLE [dbo].[Status]
GO
CREATE TABLE [dbo].[Status] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [Code] int NOT NULL,
   [Aciklama] nvarchar(50) NOT NULL
)
GO

ALTER TABLE [dbo].[Status]
ADD CONSTRAINT [PK_Status]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[Status] ON
INSERT INTO [dbo].[Status] ([Id], [Code], [Aciklama])
VALUES
(1, 10, N'Şipariş Oluşturdu'),
(2, 20, N'Ödeme Bekleniyor'),
(3, 30, N'Ödeme Alındı'),
(4, 40, N'Sipariş Onaylandı'),
(5, 50, N'Sipariş Hazırlanıyor'),
(7, 60, N'Kargoya Verildi'),
(9, 70, N'Teslim Edildi'),
(10, 80, N'İptal')
GO
SET IDENTITY_INSERT [dbo].[Status] OFF

-- ===============================
-- dbo.StatusForReturn
-- ===============================

IF OBJECT_ID('dbo.StatusForReturn', 'U') IS NOT NULL
    DROP TABLE [dbo].[StatusForReturn]
GO
CREATE TABLE [dbo].[StatusForReturn] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [Code] int NOT NULL,
   [Aciklama] nvarchar(50) NOT NULL
)
GO
SET IDENTITY_INSERT [dbo].[StatusForReturn] ON
INSERT INTO [dbo].[StatusForReturn] ([Id], [Code], [Aciklama])
VALUES
(1, 110, N'İade Kargosu Bekleniyor'),
(3, 120, N'İade Süreci Tamamlandı'),
(7, 180, N'İade Talebiniz İptal Edildi')
GO
SET IDENTITY_INSERT [dbo].[StatusForReturn] OFF

-- ===============================
-- dbo.User
-- ===============================

IF OBJECT_ID('dbo.User', 'U') IS NOT NULL
    DROP TABLE [dbo].[User]
GO
CREATE TABLE [dbo].[User] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [FirstName] nvarchar(50) NOT NULL,
   [LastName] nvarchar(50) NOT NULL,
   [Email] nvarchar(100) NOT NULL,
   [PasswordHash] nvarchar(254) NULL,
   [PhoneNumber] nvarchar(20) NULL,
   [BirthDate] date NULL,
   [IsActive] bit NOT NULL,
   [RoleId] int NULL,
   [AcceptMembershipAgreement] bit NULL,
   [AcceptKvkk] bit NULL,
   [AgreementAcceptedAt] datetime2 NULL,
   [AgreementAcceptedIp] nvarchar(100) NULL,
   [IsEmailConfirmed] bit NOT NULL,
   [ResetPasswordToken] nvarchar(200) NULL,
   [ResetPasswordTokenExpire] datetime NULL,
   [RememberMeToken] nvarchar(200) NULL,
   [RememberMeExpire] datetime NULL,
   [EmailConfirmCode] nvarchar(10) NULL,
   [EmailConfirmCodeExpire] datetime NULL,
   [EmailConfirmAttemptCount] int NULL,
   [EmailConfirmLastSentAt] datetime NULL,
   [GoogleId] nvarchar(100) NULL
)
GO

ALTER TABLE [dbo].[User]
ADD CONSTRAINT [PK__User__3214EC077669D901]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[User] ON
INSERT INTO [dbo].[User] ([Id], [FirstName], [LastName], [Email], [PasswordHash], [PhoneNumber], [BirthDate], [IsActive], [RoleId], [AcceptMembershipAgreement], [AcceptKvkk], [AgreementAcceptedAt], [AgreementAcceptedIp], [IsEmailConfirmed], [ResetPasswordToken], [ResetPasswordTokenExpire], [RememberMeToken], [RememberMeExpire], [EmailConfirmCode], [EmailConfirmCodeExpire], [EmailConfirmAttemptCount], [EmailConfirmLastSentAt], [GoogleId])
VALUES
(2003, N'Can', N'Gürel', N'admin@admin.com', N'AQAAAAIAAYagAAAAEBCwp9AumgSg+KAR1R4NO6yyz3Dh9O8h4TSv9okU1MDWU7uDmT00cMgYv+W6M0RsoA==', N'321321', '2027-01-01T00:00:00', 1, 1, NULL, NULL, NULL, NULL, 1, NULL, NULL, N'a353203d3e4145cd93b95cbc9ff8efac', '2026-05-12T14:15:17', N'349997', '2026-04-18T21:12:28', 2, '2026-04-18T21:02:28', NULL),
(2004, N'Ali', N'Veli', N'customer@customer.com', N'AQAAAAIAAYagAAAAEIfDOAtnAe0Y0ZCIgsJr/DvK5M8WbbfGGdyi5/mVzXCzJYNu2fZPDlfXVcm7CPVkDA==', N'32132', '2026-01-29T00:00:00', 1, 2, NULL, NULL, NULL, NULL, 1, NULL, NULL, NULL, NULL, N'349997', '2026-04-18T21:12:28', 2, '2026-04-18T21:02:28', NULL),
(7023, N'Mehmet Can ', N'Gürel', N'mehmetcangurel@gmail.com', N'AQAAAAIAAYagAAAAEBiD4NYM99gNwWchPIRud1MNv/QIcjtd0qCrA+uozNYOECW1DOOmWw2pLiHSoyc3+g==', N'(555) 555 55 55', '1978-01-01T00:00:00', 1, 2, 1, 1, '2026-04-18T22:33:44', N'::1', 1, N'649d79d037fa475db66abd85ebc431a6', '2026-11-11T20:15:58', NULL, NULL, NULL, NULL, 0, NULL, NULL),
(7024, N'Hakkı', N'Makkı', N'mcan_78@yahoo.com', N'AQAAAAIAAYagAAAAEDBkEoeaCE6KlLATN24GYgCLeQyS98AGDj+XbItnE5odln7NUhldi8iE7U1Nu4LHXg==', N'(544) 421 94 02', '2028-05-01T00:00:00', 1, 2, 1, 1, '2026-05-02T21:46:17', N'::1', 0, NULL, NULL, NULL, NULL, N'323775', '2026-05-02T18:56:17', 0, '2026-05-02T18:46:17', NULL),
(7025, N'Mehmet Can', N'Gürel', N'q@d.com', N'AQAAAAIAAYagAAAAEGQJhXYU1+MGtd2ig/t1AKLQdwmWrEPoh3Grs7RrQrK7v9u6jgAZcYzY2rDBaBgqwA==', N'(555) 555 55 55', '2019-04-12T00:00:00', 1, 2, 1, 1, '2026-05-03T15:15:10', N'::1', 0, NULL, NULL, NULL, NULL, N'690611', '2026-05-03T12:25:09', 0, '2026-05-03T12:15:09', NULL),
(7026, N'haha', N'hehe', N's@s.com', N'AQAAAAIAAYagAAAAECwhIrfShNJdZqtFSNaD/IkFt+U9U1W+ERbr9Qg2f6kSJlJNXD3dRt6ahRG4is7TFA==', N'(555) 555 55 55', '2026-01-27T00:00:00', 1, 2, 1, 1, '2026-05-03T15:17:21', N'::1', 0, NULL, NULL, NULL, NULL, N'237532', '2026-05-03T12:27:21', 0, '2026-05-03T12:17:21', NULL)
GO
SET IDENTITY_INSERT [dbo].[User] OFF

-- ===============================
-- dbo.UserAddress
-- ===============================

IF OBJECT_ID('dbo.UserAddress', 'U') IS NOT NULL
    DROP TABLE [dbo].[UserAddress]
GO
CREATE TABLE [dbo].[UserAddress] (
   [Id] int IDENTITY(1,1) NOT NULL,
   [UserId] int NOT NULL,
   [Ad] nvarchar(100) NULL,
   [Soyad] nvarchar(100) NULL,
   [Telefon] nvarchar(100) NULL,
   [Il] nvarchar(50) NULL,
   [Ilce] nvarchar(100) NULL,
   [Mahalle] nvarchar(100) NULL,
   [Adres] nvarchar(MAX) NULL,
   [Baslik] nvarchar(40) NULL,
   [IsDefault] bit NULL
)
GO

ALTER TABLE [dbo].[UserAddress]
ADD CONSTRAINT [PK__UserAddr__3214EC07A7406E1B]
PRIMARY KEY CLUSTERED ([Id])
GO
SET IDENTITY_INSERT [dbo].[UserAddress] ON
INSERT INTO [dbo].[UserAddress] ([Id], [UserId], [Ad], [Soyad], [Telefon], [Il], [Ilce], [Mahalle], [Adres], [Baslik], [IsDefault])
VALUES
(1, 2003, N'Mehmet Can', N'Gürel', N'5444219402', N'İstanbul', N'Pendik', N'Yenişehir', N'Dedepaşa Cad. No:2 Dumankaya Trend Sitesi 13 A2 Blok :D36', N'Ev', 1),
(3, 2003, N'asas', N'as', N'as', N'Bitlis', N'Adilcevaz', N'Menderes', N'sadssdds', N's', 0),
(1017, 2004, N'xc', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'sdsdds', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sdsdds', 1),
(1018, 7023, N'Meh', N'Gürel', N'05444219402', N'İstanbul', N'Pendik', N'Göçbeyli', N'Yenişehir Mah. Dedepaşa Cad. No2 Dumankaya Trend Sitesi 13A2 D:36 Pendik İstanbul', N'sss', 0)
GO
SET IDENTITY_INSERT [dbo].[UserAddress] OFF


-- ===============================
-- STORED PROCEDURES
-- ===============================
-- dbo.sp_AdminFcmToken_Delete

IF OBJECT_ID('dbo.sp_AdminFcmToken_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_AdminFcmToken_Delete]
GO
CREATE PROCEDURE [dbo].[sp_AdminFcmToken_Delete]
    @Token NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM AdminFcmTokens WHERE Token = @Token;
END



GO

-- dbo.sp_AdminFcmToken_GetAll

IF OBJECT_ID('dbo.sp_AdminFcmToken_GetAll', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_AdminFcmToken_GetAll]
GO
CREATE PROCEDURE sp_AdminFcmToken_GetAll
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Token
    FROM AdminFcmTokens
END



GO

-- dbo.sp_AdminFcmToken_Insert

IF OBJECT_ID('dbo.sp_AdminFcmToken_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_AdminFcmToken_Insert]
GO
CREATE PROCEDURE [dbo].[sp_AdminFcmToken_Insert]
    @Token NVARCHAR(500),
    @UserAgent NVARCHAR(500) = NULL,
    @DeviceName NVARCHAR(100) = NULL,
    @UserName NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM AdminFcmTokens WHERE Token = @Token)
    BEGIN
        INSERT INTO AdminFcmTokens (Token, UserAgent, DeviceName, UserName, LastUpdated)
        VALUES (@Token, @UserAgent, @DeviceName, @UserName, GETDATE());
    END
    ELSE
    BEGIN
        UPDATE AdminFcmTokens 
        SET UserAgent   = @UserAgent,
            DeviceName  = @DeviceName,
            UserName    = @UserName,
            LastUpdated = GETDATE()
        WHERE Token = @Token;
    END
END



GO

-- dbo.sp_AppLog_GetRecent

IF OBJECT_ID('dbo.sp_AppLog_GetRecent', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_AppLog_GetRecent]
GO

CREATE PROCEDURE [dbo].[sp_AppLog_GetRecent]
    @Take INT = 200
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@Take) *
    FROM AppLogs
    ORDER BY LogDate DESC
END



GO

-- dbo.sp_AppLog_Insert

IF OBJECT_ID('dbo.sp_AppLog_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_AppLog_Insert]
GO
CREATE PROCEDURE [dbo].[sp_AppLog_Insert]
    @LogLevel NVARCHAR(20),
    @Module NVARCHAR(100) = NULL,
    @Action NVARCHAR(200) = NULL,
    @Message NVARCHAR(MAX) = NULL,
    @Exception NVARCHAR(MAX) = NULL,
    @UserId INT = NULL,
    @UserName NVARCHAR(100) = NULL,
    @IpAddress NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO AppLogs (LogLevel, LogDate, Module, Action, Message, Exception, UserId, UserName, IpAddress)
    VALUES (@LogLevel, GETDATE(), @Module, @Action, @Message, @Exception, @UserId, @UserName, @IpAddress);
END




GO

-- dbo.sp_Cart_DecreaseQuantity

IF OBJECT_ID('dbo.sp_Cart_DecreaseQuantity', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_DecreaseQuantity]
GO
CREATE PROCEDURE [dbo].[sp_Cart_DecreaseQuantity]
    @CartId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Quantity INT;

    SELECT @Quantity = Quantity
    FROM Cart
    WHERE Id = @CartId
      AND IsActive = 1;

    IF (@Quantity > 1)
    BEGIN
        UPDATE Cart
        SET 
            Quantity = Quantity - 1,
            TotalAmount = (Quantity - 1) * UnitPrice
        WHERE Id = @CartId;
    END
    ELSE
    BEGIN
        -- 1’den 0’a düşüyorsa satırı sil
        DELETE FROM Cart WHERE Id = @CartId;
    END
END







































GO

-- dbo.sp_Cart_Delete

IF OBJECT_ID('dbo.sp_Cart_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_Delete]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-13 16:12:55
-- Generated at (UTC): 2026-02-13 13:12:55
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Cart_Delete]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Cart]
    WHERE [Id] = @Id;
END






































GO

-- dbo.sp_Cart_DeleteById

IF OBJECT_ID('dbo.sp_Cart_DeleteById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_DeleteById]
GO
CREATE PROCEDURE [dbo].[sp_Cart_DeleteById]
    @CartId INT
AS
BEGIN
    DELETE FROM [Cart]
    WHERE Id = @CartId;

    -- Silinen satır sayısını döndür
    SELECT @@ROWCOUNT AS Result;
END

















































GO

-- dbo.sp_Cart_DeleteSoft

IF OBJECT_ID('dbo.sp_Cart_DeleteSoft', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_DeleteSoft]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-13 16:12:55
-- Generated at (UTC): 2026-02-13 13:12:55
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Cart_DeleteSoft]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Cart]
    SET [IsActive] = 0
    WHERE [Id] = @Id;
END






































GO

-- dbo.sp_Cart_GetById

IF OBJECT_ID('dbo.sp_Cart_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_GetById]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-13 16:12:55
-- Generated at (UTC): 2026-02-13 13:12:55
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Cart_GetById]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,ProductId,ProductCode,ProductName,UnitPrice,Quantity,TotalAmount,UserId,cart_id_token,CurrencyCode
    FROM [dbo].[Cart]
    WHERE [Id] = @Id
      AND IsActive = 1
END






































GO

-- dbo.sp_Cart_GetById_withImage

IF OBJECT_ID('dbo.sp_Cart_GetById_withImage', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_GetById_withImage]
GO


CREATE PROCEDURE [dbo].[sp_Cart_GetById_withImage]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT t1.Id,t1.ProductId,t1.ProductCode,t1.ProductName,t1.UnitPrice,t1.Quantity,t1.TotalAmount,t1.UserId,t1.cart_id_token,t1.CurrencyCode,
    t2.ImagePath AS MainImagePath
    FROM [dbo].[Cart] t1
    LEFT OUTER JOIN [dbo].[ProductImage] t2 on t1.ProductId = t2.ProductId and t2.IsMain = 1
    WHERE t1.[Id] = @Id
      AND IsActive = 1
END






































GO

-- dbo.sp_Cart_GetByProductId

IF OBJECT_ID('dbo.sp_Cart_GetByProductId', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_GetByProductId]
GO
CREATE PROCEDURE sp_Cart_GetByProductId
    @ProductId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        c.Id,
        c.ProductId,
        c.ProductName,
        c.ProductCode,
        c.Quantity,
        c.UnitPrice,
        c.TotalAmount,
        c.CurrencyCode,
        c.InsertDate,
        c.IsActive,
        c.cart_id_token,
        c.UserId,
        CASE 
            WHEN c.UserId IS NOT NULL 
                THEN u.FirstName + ' ' + u.LastName
            ELSE 'Misafir Kullanıcı'
        END AS KullaniciAdi,
        CASE 
            WHEN c.UserId IS NOT NULL 
                THEN u.Email
            ELSE NULL
        END AS Email
    FROM Cart c
    LEFT JOIN [User] u ON u.Id = c.UserId
    WHERE c.ProductId = @ProductId
    ORDER BY c.InsertDate DESC;
END


GO

-- dbo.sp_Cart_IncreaseQuantity

IF OBJECT_ID('dbo.sp_Cart_IncreaseQuantity', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_IncreaseQuantity]
GO
CREATE PROCEDURE [dbo].[sp_Cart_IncreaseQuantity]
    @CartId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CurrentQty INT, @ProductId INT, @StockAmount INT;

    -- Mevcut sepet bilgilerini al
    SELECT @CurrentQty = Quantity, @ProductId = ProductId
    FROM Cart
    WHERE Id = @CartId AND IsActive = 1;

    -- Ürünün stok miktarını al
    SELECT @StockAmount = StockAmount
    FROM Product
    WHERE Id = @ProductId;

    -- Stok yeterliyse güncelle
    IF @CurrentQty < @StockAmount
    BEGIN
        UPDATE Cart
        SET 
            Quantity = Quantity + 1,
            TotalAmount = (Quantity + 1) * UnitPrice
        WHERE Id = @CartId AND IsActive = 1;
    END
END



GO

-- dbo.sp_Cart_Inserorj

IF OBJECT_ID('dbo.sp_Cart_Inserorj', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_Inserorj]
GO
CREATE PROCEDURE [dbo].[sp_Cart_Inserorj]
(
    @ProductId     INT,
    @ProductCode   NVARCHAR(100),
    @ProductName   NVARCHAR(100),
    @UnitPrice     DECIMAL(9,2),
    @Quantity      INT,
    @UserId        INT
)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Cart
    (
        ProductId,
        ProductCode,
        ProductName,
        UnitPrice,
        Quantity,
        TotalAmount,
        UserId
    )
      OUTPUT INSERTED.Id
    VALUES
    (
        @ProductId,
        @ProductCode,
        @ProductName,
        @UnitPrice,
        @Quantity,
        @UnitPrice * @Quantity,
        @UserId
    );

END















































GO

-- dbo.sp_Cart_Insert

IF OBJECT_ID('dbo.sp_Cart_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_Insert]
GO
-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-13 16:12:55
-- Generated at (UTC): 2026-02-13 13:12:55
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Cart_Insert]
    @ProductId int,
    @ProductCode nvarchar(50),
    @ProductName nvarchar(255),
    @UnitPrice decimal(9,2),
    @Quantity int,
    @TotalAmount decimal(9,2),
    @UserId int = NULL,
    @cart_id_token nvarchar(200) = NULL,
    @CurrencyCode nvarchar(10)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Cart]
    ([ProductId], [ProductCode], [ProductName], [UnitPrice], [Quantity], [TotalAmount], [UserId], [InsertDate], [IsActive], [cart_id_token], [CurrencyCode])
    VALUES
    (@ProductId, @ProductCode, @ProductName, @UnitPrice, @Quantity, @TotalAmount, @UserId, GETDATE(), 1, @cart_id_token, @CurrencyCode);

    SELECT SCOPE_IDENTITY() AS NewId;
END






































GO

-- dbo.sp_Cart_List

IF OBJECT_ID('dbo.sp_Cart_List', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_List]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-13 16:12:55
-- Generated at (UTC): 2026-02-13 13:12:55
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Cart_List]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,ProductId,ProductCode,ProductName,UnitPrice,Quantity,TotalAmount,UserId,cart_id_token,CurrencyCode
    FROM [dbo].[Cart]
    WHERE IsActive = 1
END






































GO

-- dbo.sp_Cart_ListByCartToken

IF OBJECT_ID('dbo.sp_Cart_ListByCartToken', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_ListByCartToken]
GO
-- ShippingSetting tablosu bu veritabanında yoksa önce 1_ShippingSetting.sql'i çalıştır.
-- Tek fark: sabit 0 yerine kargo ücreti ShippingSetting tablosundan, sepetin para birimine göre gelir.
-- Tabloda o para birimi için kayıt yoksa kargo 0 olur.

CREATE PROCEDURE [dbo].[sp_Cart_ListByCartToken]
    @cart_id_token NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    -- Cart items
    SELECT
        t1.Id,
        t1.ProductId,
        t2.ProductCode,
        t2.ProductName,
        t2.UnitPrice,
		ISNULL(t2.StockAmount,0) AS StockAmount,
        t1.Quantity,
        t2.UnitPrice * t1.Quantity AS LineTotal,
        UserId,
        t1.cart_id_token,
        t1.CurrencyCode,
        t3.ImagePath MainImagePath
    FROM [Cart] t1
    LEFT OUTER JOIN [Product] t2 on t1.ProductId = t2.Id
    LEFT OUTER JOIN [ProductImage] t3 on t1.ProductId = t3.ProductId  and t3.IsMain=1
    WHERE t1.cart_id_token = @cart_id_token
      AND t1.Quantity > 0;

    -- Summary
    SELECT
        SUM(t2.UnitPrice * t1.Quantity) AS TotalAmount,
        CAST(ISNULL(MAX(s.CargoAmount), 0) AS decimal(18,2)) AS CargoAmount,
        SUM(t2.UnitPrice * t1.Quantity) + CAST(ISNULL(MAX(s.CargoAmount), 0) AS decimal(18,2)) AS GrandTotal,
        t1.CurrencyCode
    FROM [Cart] t1
    INNER JOIN [Product] t2 ON t1.ProductId = t2.Id
    LEFT OUTER JOIN [ShippingSetting] s ON s.CurrencyCode = t1.CurrencyCode
    WHERE t1.cart_id_token = @cart_id_token
      AND t1.Quantity > 0
    GROUP BY t1.CurrencyCode;

END


GO

-- dbo.sp_Cart_ListByUserId

IF OBJECT_ID('dbo.sp_Cart_ListByUserId', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_ListByUserId]
GO
-- 1_ShippingSetting.sql çalıştırıldıktan SONRA çalıştır.
-- Tek fark: sabit "1" yerine kargo ücreti ShippingSetting tablosundan, sepetin para birimine göre gelir.
-- Tabloda o para birimi için kayıt yoksa kargo 0 olur.

CREATE PROCEDURE [dbo].[sp_Cart_ListByUserId]
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Cart items
    SELECT
        t1.Id,
        t1.ProductId,
        t2.ProductCode,
        t2.ProductName,
        t2.UnitPrice,
		ISNULL(t2.StockAmount,0) AS StockAmount,
        t1.Quantity,
        t2.UnitPrice * t1.Quantity AS LineTotal,
        UserId,
        t1.cart_id_token,
        t1.CurrencyCode,
        t3.ImagePath MainImagePath
    FROM [Cart] t1
    LEFT OUTER JOIN [Product] t2 on t1.ProductId = t2.Id
    LEFT OUTER JOIN [ProductImage] t3 on t1.ProductId = t3.ProductId  and t3.IsMain=1
    WHERE t1.UserId = @UserId
      AND t1.Quantity > 0;


    -- Summary
    SELECT
        SUM(t2.UnitPrice * t1.Quantity) AS TotalAmount,
        ISNULL(MAX(s.CargoAmount), 0)   AS CargoAmount,
        SUM(t2.UnitPrice * t1.Quantity) + ISNULL(MAX(s.CargoAmount), 0) AS GrandTotal,
        t1.CurrencyCode
    FROM [Cart] t1
    INNER JOIN [Product] t2 ON t1.ProductId = t2.Id
    LEFT OUTER JOIN [ShippingSetting] s ON s.CurrencyCode = t1.CurrencyCode
    WHERE t1.UserId = @UserId
      AND t1.Quantity > 0
    GROUP BY t1.CurrencyCode;

END


GO

-- dbo.sp_Cart_ListByUserIdA

IF OBJECT_ID('dbo.sp_Cart_ListByUserIdA', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_ListByUserIdA]
GO
CREATE PROCEDURE [dbo].[sp_Cart_ListByUserIdA]
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TotalAmount DECIMAL(9,2);
    DECLARE @CargoAmount DECIMAL(9,2);

    SELECT 1
END









































GO

-- dbo.sp_Cart_PagedList

IF OBJECT_ID('dbo.sp_Cart_PagedList', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_PagedList]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-13 16:12:55
-- Generated at (UTC): 2026-02-13 13:12:55
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Cart_PagedList]
    @Page INT,
    @PageSize INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,ProductId,ProductCode,ProductName,UnitPrice,Quantity,TotalAmount,UserId,cart_id_token,CurrencyCode
    FROM [dbo].[Cart]
    WHERE IsActive = 1
    ORDER BY [Id] DESC
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(1) AS TotalCount
    FROM [dbo].[Cart]
    WHERE IsActive = 1
END







































GO

-- dbo.sp_Cart_Save

IF OBJECT_ID('dbo.sp_Cart_Save', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_Save]
GO
CREATE PROCEDURE [dbo].[sp_Cart_Save]
    @ProductId int,
    @ProductCode nvarchar(50),
    @ProductName nvarchar(255),
    @UnitPrice decimal(9,2),
    @Quantity int,
    @TotalAmount decimal(9,2),
    @UserId int = NULL,
    @cart_id_token nvarchar(200) = NULL,
    @CurrencyCode nvarchar(10)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ExistingCartId INT;


    SELECT @ExistingCartId = Id
    FROM Cart
    WHERE ProductId = @ProductId
      AND IsActive = 1
      AND (
            (@UserId IS NOT NULL AND UserId = @UserId)
         OR (@UserId IS NULL AND cart_id_token = @cart_id_token)
      );

    IF @ExistingCartId IS NOT NULL
    BEGIN
        -- 🔄 UPDATE
        UPDATE Cart
        SET
            Quantity = Quantity + @Quantity,
            TotalAmount = (Quantity + @Quantity) * @UnitPrice
        WHERE Id = @ExistingCartId;

        SELECT @ExistingCartId AS CartId;
    END
    ELSE
    BEGIN
   
        SELECT @TotalAmount =  @Quantity * @UnitPrice

        INSERT INTO Cart
        (
            ProductId,
            ProductCode,
            ProductName,
            UnitPrice,
            Quantity,
            TotalAmount,
            UserId,
            InsertDate,
            IsActive,
            cart_id_token,
            CurrencyCode
        )
        VALUES
        (
            @ProductId,
            @ProductCode,
            @ProductName,
            @UnitPrice,
            @Quantity,
            @TotalAmount,
            @UserId,
            GETDATE(),
            1,
            @cart_id_token,
            @CurrencyCode
        );

        SELECT SCOPE_IDENTITY() AS CartId;
    END
END








































GO

-- dbo.sp_Cart_Update

IF OBJECT_ID('dbo.sp_Cart_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_Update]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-13 16:12:55
-- Generated at (UTC): 2026-02-13 13:12:55
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Cart_Update]
    @Id int,
    @ProductId int,
    @ProductCode nvarchar(50),
    @ProductName nvarchar(255),
    @UnitPrice decimal(9,2),
    @Quantity int,
    @TotalAmount decimal(9,2),
    @UserId int = NULL,
    @cart_id_token nvarchar(200) = NULL,
    @CurrencyCode nvarchar(10)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Cart]
    SET
        [ProductId] = @ProductId,
        [ProductCode] = @ProductCode,
        [ProductName] = @ProductName,
        [UnitPrice] = @UnitPrice,
        [Quantity] = @Quantity,
        [TotalAmount] = @TotalAmount,
        [UserId] = @UserId,
        [UpdateDate] = GETDATE(),
        [cart_id_token] = @cart_id_token,
        [CurrencyCode] = @CurrencyCode
    WHERE [Id] = @Id;
END






































GO

-- dbo.sp_Cart_UpdateQuantity

IF OBJECT_ID('dbo.sp_Cart_UpdateQuantity', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Cart_UpdateQuantity]
GO
CREATE PROCEDURE [dbo].[sp_Cart_UpdateQuantity]
    @CartId INT,
    @Quantity INT
AS
BEGIN
    UPDATE [Cart]
    SET 
        Quantity = @Quantity,
        TotalAmount = UnitPrice * @Quantity
    WHERE Id = @CartId;

    -- Güncellenen satır sayısını döndür
    SELECT @@ROWCOUNT AS Result;
END

















































GO

-- dbo.sp_Category_Delete

IF OBJECT_ID('dbo.sp_Category_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Category_Delete]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-18 00:25:26
-- Generated at (UTC): 2026-01-17 21:25:26
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Category_Delete]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Category]
    WHERE [Id] = @Id;
END














































GO

-- dbo.sp_Category_DeleteSoft

IF OBJECT_ID('dbo.sp_Category_DeleteSoft', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Category_DeleteSoft]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-18 00:25:26
-- Generated at (UTC): 2026-01-17 21:25:26
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Category_DeleteSoft]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Category]
    SET [IsActive] = 0
    WHERE [Id] = @Id;
END














































GO

-- dbo.sp_Category_GetById

IF OBJECT_ID('dbo.sp_Category_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Category_GetById]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-18 00:25:26
-- Generated at (UTC): 2026-01-17 21:25:26
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Category_GetById]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM [dbo].[Category]
    WHERE [Id] = @Id
      AND IsActive = 1
END














































GO

-- dbo.sp_Category_HasProducts

IF OBJECT_ID('dbo.sp_Category_HasProducts', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Category_HasProducts]
GO
CREATE PROCEDURE sp_Category_HasProducts
    @CategoryId INT
AS
BEGIN
    SELECT COUNT(1)
    FROM ProductCategory
    WHERE CategoryId = @CategoryId
END





















GO

-- dbo.sp_Category_Insert

IF OBJECT_ID('dbo.sp_Category_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Category_Insert]
GO
-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-18 00:25:26
-- Generated at (UTC): 2026-01-17 21:25:26
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Category_Insert]
    @Name nvarchar(50)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Category]
    ([Name], [IsActive])
    VALUES
    (@Name, 1);

    SELECT SCOPE_IDENTITY() AS NewId;
END














































GO

-- dbo.sp_Category_List

IF OBJECT_ID('dbo.sp_Category_List', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Category_List]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-18 00:25:26
-- Generated at (UTC): 2026-01-17 21:25:26
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Category_List]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM [dbo].[Category]
    WHERE IsActive = 1
END














































GO

-- dbo.sp_Category_PagedList

IF OBJECT_ID('dbo.sp_Category_PagedList', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Category_PagedList]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-18 00:25:26
-- Generated at (UTC): 2026-01-17 21:25:26
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Category_PagedList]
    @Page INT,
    @PageSize INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM [dbo].[Category]
    WHERE IsActive = 1
    ORDER BY [Id] DESC
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(1) AS TotalCount
    FROM [dbo].[Category]
    WHERE IsActive = 1
END














































GO

-- dbo.sp_Category_Update

IF OBJECT_ID('dbo.sp_Category_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Category_Update]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-18 00:25:26
-- Generated at (UTC): 2026-01-17 21:25:26
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Category_Update]
    @Id int,
    @Name nvarchar(50)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Category]
    SET
        [Name] = @Name
    WHERE [Id] = @Id;
END














































GO

-- dbo.sp_CategoryHasProducts

IF OBJECT_ID('dbo.sp_CategoryHasProducts', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_CategoryHasProducts]
GO
CREATE PROCEDURE sp_CategoryHasProducts
    @CategoryId INT
AS
BEGIN
    SELECT COUNT(1)
    FROM ProductCategory
    WHERE CategoryId = @CategoryId
END























GO

-- dbo.sp_CheckStockMyCardId

IF OBJECT_ID('dbo.sp_CheckStockMyCardId', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_CheckStockMyCardId]
GO
CREATE PROCEDURE [dbo].[sp_CheckStockMyCardId]
    @CartId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Stok yetersiz olan ürünleri bul
    SELECT 
        c.Id          AS CartId,
        c.ProductId,
        p.ProductCode,
        p.ProductName,
        c.Quantity    AS CartQuantity,
        p.StockAmount AS StockAmount
    INTO #InsufficientItems
    FROM Cart c
    INNER JOIN Product p ON c.ProductId = p.Id
    WHERE c.Id   = @CartId
      AND c.Quantity > 0
      AND c.Quantity > p.StockAmount;

    -- Yetersiz stok varsa hata döndür
    IF EXISTS (SELECT 1 FROM #InsufficientItems)
    BEGIN
        SELECT 
            0                                           AS IsSuccess,
            'INSUFFICIENT_STOCK'                        AS ErrorCode,
            p.ProductName + ' ürününde yeterli stok yok. ' +
            'Sepetteki adet: ' + CAST(p.CartQuantity AS NVARCHAR) + 
            ', Mevcut stok: ' + CAST(p.StockAmount AS NVARCHAR)   AS [Message],
            p.CartId,
            p.ProductId,
            p.ProductCode,
            p.ProductName,
            p.CartQuantity,
            p.StockAmount
        FROM #InsufficientItems p;
    END
    ELSE
    BEGIN
        -- Tüm ürünler stokta yeterli
        SELECT 
            1                               AS IsSuccess,
            'OK'                            AS ErrorCode,
            'Stok kontrolü başarılı.'       AS Message,
            NULL AS CartId,
            NULL AS ProductId,
            NULL AS ProductCode,
            NULL AS ProductName,
            NULL AS CartQuantity,
            NULL AS StockAmount;
    END

    DROP TABLE #InsufficientItems;
END



GO

-- dbo.sp_Currency_Delete

IF OBJECT_ID('dbo.sp_Currency_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Currency_Delete]
GO
CREATE PROCEDURE [dbo].[sp_Currency_Delete]
(
    @Id INT
)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Currency
    SET
        IsActive    = 0
    WHERE Id = @Id;
END

















































GO

-- dbo.sp_Currency_GetById

IF OBJECT_ID('dbo.sp_Currency_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Currency_GetById]
GO
CREATE PROCEDURE [dbo].[sp_Currency_GetById]
(
    @Id INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        Id,
        Code,
        Name,
        Symbol,
        IsDefault,
        IsActive
    FROM dbo.Currency
    WHERE Id = @Id;
END

















































GO

-- dbo.sp_Currency_GetDefault

IF OBJECT_ID('dbo.sp_Currency_GetDefault', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Currency_GetDefault]
GO
CREATE PROCEDURE [dbo].[sp_Currency_GetDefault]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1 *
    FROM dbo.Currency
    WHERE IsDefault = 1 AND IsActive = 1;
END

















































GO

-- dbo.sp_Currency_Insert

IF OBJECT_ID('dbo.sp_Currency_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Currency_Insert]
GO
CREATE PROCEDURE [dbo].[sp_Currency_Insert]
(
    @Code         NVARCHAR(10),
    @Name         NVARCHAR(50),
    @Symbol       NVARCHAR(10),
    @IsDefault    BIT
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Eğer default yapılacaksa diğerlerini kapat
    IF @IsDefault = 1
    BEGIN
        UPDATE dbo.Currency SET IsDefault = 0;
    END

    INSERT INTO dbo.Currency
    (
        Code, Name, Symbol,  IsDefault,IsActive
    )
    VALUES
    (
        @Code, @Name, @Symbol,  @IsDefault,1
    );
END

















































GO

-- dbo.sp_Currency_List

IF OBJECT_ID('dbo.sp_Currency_List', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Currency_List]
GO
CREATE PROCEDURE [dbo].[sp_Currency_List]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        Id,
        Code,
        Name,
        Symbol,
        IsDefault,
        IsActive
    FROM dbo.Currency
    WHERE IsActive = 1
    ORDER BY IsDefault DESC, Name;
END

















































GO

-- dbo.sp_Currency_Update

IF OBJECT_ID('dbo.sp_Currency_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Currency_Update]
GO
CREATE PROCEDURE [dbo].[sp_Currency_Update]
(
    @Id   INT,
    @Code         NVARCHAR(10),
    @Name         NVARCHAR(50),
    @Symbol       NVARCHAR(10),
    @IsDefault    BIT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @IsDefault = 1
    BEGIN
        UPDATE dbo.Currency SET IsDefault = 0;
    END

    UPDATE dbo.Currency
    SET
        Code         = @Code,
        Name         = @Name,
        Symbol       = @Symbol,
        IsDefault    = @IsDefault
    WHERE Id = @Id;
END

















































GO

-- dbo.sp_Find

IF OBJECT_ID('dbo.sp_Find', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Find]
GO
CREATE PROCEDURE sp_Find
    @SearchText NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        s.name AS SchemaName,
        o.name AS ObjectName,
        o.type_desc AS ObjectType
    FROM sys.sql_modules m
    INNER JOIN sys.objects o ON m.object_id = o.object_id
    INNER JOIN sys.schemas s ON o.schema_id = s.schema_id
    WHERE m.definition LIKE '%' + @SearchText + '%'
      AND o.type IN ('P', 'V') -- P: Procedure, V: View
    ORDER BY s.name, o.name;
END













GO

-- dbo.sp_Order_CancelLastStatus

IF OBJECT_ID('dbo.sp_Order_CancelLastStatus', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_CancelLastStatus]
GO
Create   PROCEDURE [dbo].[sp_Order_CancelLastStatus]
    @OrderId INT,
    @UserId INT
AS
BEGIN

    DECLARE @LastOrderStatusId int

    SELECT TOP 1 
    @LastOrderStatusId = Id
    FROM [OrderStatus] 
    WHERE OrderId = @OrderId
    and Iptal =0
    ORDER BY IslemTarihi DESC;

    UPDATE OrderStatus 
    SET Iptal=1 , IptalTarihi = GETDATE(), IptalUserid =@UserId
    WHERE Id = @LastOrderStatusId
     
END





































GO

-- dbo.sp_Order_Create

IF OBJECT_ID('dbo.sp_Order_Create', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_Create]
GO


CREATE PROCEDURE [dbo].[sp_Order_Create]
    @UserId INT,
    @AddressId INT,
    @CargoAmount DECIMAL(9,2)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @CurrencyCode nvarchar(10)
        SELECT 
        TOP 1 @CurrencyCode = t1.CurrencyCode
        FROM [Cart] t1
        WHERE t1.UserId = @UserId
        AND t1.Quantity > 0
        GROUP BY t1.CurrencyCode;

        DECLARE @OrderId INT;

        -- 1️⃣ OrderHeader
        INSERT INTO OrderHeader
        (
            UserId,
            AddressId,
            OrderDate,
            CargoAmount,
            CurrencyCode
        )
        VALUES
        (
            @UserId,
            @AddressId,
            GETDATE(),
            @CargoAmount,
            @CurrencyCode
        );

        SET @OrderId = SCOPE_IDENTITY();

        -- 2️⃣ OrderDetail (Cart’tan snapshot)
        INSERT INTO OrderDetail
        (
            OrderId,
            ProductId,
            ProductCode,
            ProductName,
            ProductDesc,
            UnitPrice,
            Quantity,
            LineTotal,
            DisplayNo
        )
        SELECT
            @OrderId,
            p.Id,
            p.ProductCode,
            p.ProductName,
            p.ProductDesc,
            p.UnitPrice,
            c.Quantity,
            p.UnitPrice * c.Quantity,
            ROW_NUMBER() OVER (ORDER BY c.Id)
        FROM Cart c
        INNER JOIN Product p ON c.ProductId = p.Id
        WHERE c.UserId = @UserId
          AND c.Quantity > 0;

        -- 3️⃣ Cart temizleme (istersen soft yaparız)
        DELETE FROM Cart WHERE UserId = @UserId;

        INSERT INTO [dbo].[OrderStatus]
           ([OrderId]
           ,[StatusCode]
           ,[IslemTarihi]
           ,[IslemUserid]
           ,[Iptal])
        SELECT @OrderId,10,GETDATE(),@UserId,0

        INSERT INTO [dbo].[OrderStatus]
           ([OrderId]
           ,[StatusCode]
          ,[IslemTarihi]
           ,[IslemUserid]
           ,[Iptal])
        SELECT @OrderId,20,  DATEADD(SECOND, 1, GETDATE()) ,@UserId,0


		INSERT INTO [dbo].[OrderAddress]
		([OrderHeaderId],[UserId],[Ad],[Soyad],[Telefon],[Il],[Ilce],[Mahalle],[Adres],[Baslik],[IsDefault])

		select @OrderId,t2.UserId,t2.Ad,t2.Soyad,t2.Telefon,t2.Il,t2.Ilce,t2.Mahalle,t2.Adres,t2.Baslik,t2.IsDefault 
		from  UserAddress t2 
		where t2.UserId = @UserId
		and t2.Id = @AddressId


        COMMIT;


        -- 4️⃣ Output
        SELECT 
            @OrderId AS OrderId,
            'Siparişiniz oluşturuldu. Ödeme bekleniyor.' AS Message;

    END TRY
    BEGIN CATCH
        ROLLBACK;
        THROW;
    END CATCH
END















































GO

-- dbo.sp_Order_GetAllStatus

IF OBJECT_ID('dbo.sp_Order_GetAllStatus', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_GetAllStatus]
GO
CREATE   PROCEDURE [dbo].[sp_Order_GetAllStatus]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        s.Code,
        s.Aciklama
    FROM  [Status] s 
    WHERE s.Code <80
    ORDER BY s.Code;

END

































GO

-- dbo.sp_Order_GetById

IF OBJECT_ID('dbo.sp_Order_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_GetById]
GO
CREATE PROCEDURE [dbo].[sp_Order_GetById]
    @OrderId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Header
    SELECT
        oh.Id,
        oh.OrderDate,
        oh.CargoAmount,
        oh.UserId,
        oh.AddressId,
        (SELECT SUM(LineTotal) FROM OrderDetail WHERE OrderId = oh.Id) AS ProductTotal,
        (SELECT SUM(LineTotal) FROM OrderDetail WHERE OrderId = oh.Id) + oh.CargoAmount AS GrandTotal
    FROM OrderHeader oh
    WHERE oh.Id = @OrderId;

    -- Detail
    SELECT
        ProductCode,
        ProductName,
        ProductDesc,
        UnitPrice,
        Quantity,
        LineTotal,
        DisplayNo
    FROM OrderDetail
    WHERE OrderId = @OrderId
    ORDER BY DisplayNo;
END

















































GO

-- dbo.sp_Order_GetByProductId

IF OBJECT_ID('dbo.sp_Order_GetByProductId', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_GetByProductId]
GO
CREATE PROCEDURE sp_Order_GetByProductId
    @ProductId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        od.Id               AS OrderDetailId,
        od.OrderId,
        od.ProductId,
        od.ProductCode,
        od.ProductName,
        od.Quantity,
        od.UnitPrice,
        od.LineTotal,
        oh.OrderDate,
        oh.CurrencyCode,
        oh.UserId,
        u.FirstName + ' ' + u.LastName  AS KullaniciAdi,
        u.Email,
        u.PhoneNumber
    FROM OrderDetail od
    INNER JOIN OrderHeader oh ON oh.Id = od.OrderId
    INNER JOIN [User] u       ON u.Id  = oh.UserId
    WHERE od.ProductId = @ProductId
    ORDER BY oh.OrderDate DESC;
END


GO

-- dbo.sp_Order_GetDetailedInfoById

IF OBJECT_ID('dbo.sp_Order_GetDetailedInfoById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_GetDetailedInfoById]
GO

CREATE PROCEDURE [dbo].[sp_Order_GetDetailedInfoById]
    @OrderId INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @LastStatuAciklama nvarchar(50)
    DECLARE @LastStatuCode int

        SELECT TOP 1 
        @LastStatuAciklama =t2.Aciklama,
        @LastStatuCode = t2.Code
        FROM [OrderStatus] t1
        LEFT JOIN [Status] t2 ON t1.StatusCode = t2.Code
        WHERE t1.OrderId = @OrderId
        and t1.Iptal =0
        ORDER BY t1.IslemTarihi DESC;

    -- Header
    SELECT
        oh.Id,
        oh.OrderDate,
        @LastStatuCode AS OrderStatusCode,
        @LastStatuAciklama AS OrderStatus,
        oh.CargoAmount,
        oh.UserId,
        oh.CurrencyCode,
        (SELECT SUM(LineTotal) FROM OrderDetail WHERE OrderId = oh.Id) AS ProductTotal,
        (SELECT SUM(LineTotal) FROM OrderDetail WHERE OrderId = oh.Id) + oh.CargoAmount AS GrandTotal,
        oh.KargoSirketi,
        oh.KargoyaVerilmeTarihi,
        oh.KargoTakipNo,
		(select top 1 IslemTarihi from [OrderStatus] t1 where t1.OrderId = @OrderId
        and t1.Iptal =0 and 
		t1.StatusCode = 70 --Teslim Edildi
        ORDER BY t1.IslemTarihi DESC)  As DeliveryDate 
    FROM OrderHeader oh 
    WHERE oh.Id = @OrderId;

    -- Detail
    SELECT
        t1.ProductCode,
        t1.ProductName,
        t1.ProductDesc,
        t1.UnitPrice,
        t1.Quantity,
        t1.LineTotal,
        t1.DisplayNo,
        t2.ImagePath 
    FROM OrderDetail t1
    LEFT OUTER JOIN ProductImage t2 on t1.ProductId = t2.ProductId  and t2.IsMain =1
    WHERE OrderId = @OrderId
    ORDER BY DisplayNo;

    -- Teslimat Adresi
    SELECT 
        Ad,
        Soyad,
        Telefon,
        Mahalle,
        Adres,
        Ilce,
        Il
    FROM OrderAddress 
    WHERE OrderHeaderId= @OrderId 

    -- Aktif Geçmiş Durum Listesi
    SELECT [StatusCode] AS OrderStatusCode ,[IslemTarihi],t2.Aciklama,t3.FirstName + ' ' + t3.LastName AS UserNameSurname
    FROM [OrderStatus] t1
    LEFT OUTER JOIN [Status] t2 on t1.StatusCode = t2.Code
    LEFT OUTER JOIN [User] t3 on t1.IslemUserid = t3.Id
    WHERE OrderId = @OrderId 
    AND t1.Iptal = 0
    Order by IslemTarihi Desc

    -- History Log
    SELECT  t1.[StatusCode] AS OrderStatusCode, t1.IslemTarihi,t2.Aciklama,t3.FirstName + ' ' + t3.LastName AS UserNameSurname
    FROM [OrderStatus] t1
    LEFT OUTER JOIN [Status] t2 on t1.StatusCode = t2.Code
    LEFT OUTER JOIN [User] t3 on t1.IslemUserid = t3.Id
    WHERE t1.OrderId = @OrderId
    UNION ALL
    SELECT  t1.[StatusCode] AS OrderStatusCode,t1.IptalTarihi,t2.Aciklama + ' (Statü geri alındı.)' , t3.FirstName + ' ' + t3.LastName AS UserNameSurname
    FROM [OrderStatus] t1
    LEFT OUTER JOIN [Status] t2 on t1.StatusCode = t2.Code
    LEFT OUTER JOIN [User] t3 on t1.IptalUserid = t3.Id
    WHERE t1.OrderId = @OrderId and t1.Iptal = 1
    Order by IslemTarihi ASC
    


END




































GO

-- dbo.sp_Order_GetForNewReturn

IF OBJECT_ID('dbo.sp_Order_GetForNewReturn', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_GetForNewReturn]
GO
CREATE PROCEDURE [dbo].[sp_Order_GetForNewReturn]
    @OrderId INT, @UserId INT
AS
BEGIN
   SELECT
		t1.OrderId,
		t1.Id AS OrderDetailId,
		t1.ProductId,
        t1.ProductCode,
        t1.ProductName,
        t1.ProductDesc,
        t1.UnitPrice,
        t1.Quantity,
        t1.LineTotal,
        t1.DisplayNo,
        t2.ImagePath,
		ISNULL(SUM(t3.ReturnQuantity),0) LineReturnQuantityTotal,
		ISNULL(SUM(t3.ReturnLineTotal),0) LineReturnPriceTotal,
		ISNULL(t1.Quantity - ISNULL(SUM(t3.ReturnQuantity),0),0) AvaliableQuatityForReturn,
		t4.CurrencyCode
    FROM OrderDetail t1
    LEFT OUTER JOIN ProductImage t2 on t1.ProductId = t2.ProductId  and t2.IsMain =1
	LEFT OUTER JOIN vReturnDetail t3 on t1.ProductId = t3.ProductId  and t1.Id= t3.OrderDetailId and t3.LastStatus <> 180
	LEFT OUTER JOIN OrderHeader t4 on t1.OrderId = t4.Id
	
    WHERE t1.OrderId = @OrderId AND t4.UserId = @UserId 

	GROUP BY
	t1.OrderId,
	t1.Id,
	t1.ProductId,
	t1.ProductCode,
	t1.ProductName,
	t1.ProductDesc,
	t1.UnitPrice,
	t1.Quantity,
	t1.LineTotal,
	t1.DisplayNo,
	t2.ImagePath,
	t4.CurrencyCode


	HAVING 
    ISNULL(t1.Quantity - ISNULL(SUM(t3.ReturnQuantity),0),0) > 0 -- AvaliableQuatityForReturn  > 0

    ORDER BY t1.DisplayNo


	    DECLARE @LastStatuAciklama nvarchar(50)
    DECLARE @LastStatuCode int

        SELECT TOP 1 
        ISNULL(t2.Aciklama,'') AS Aciklama,
        ISNULL(t2.Code,0) AS OrderStatusCode
        FROM [OrderStatus] t1
        LEFT JOIN [Status] t2 ON t1.StatusCode = t2.Code
        WHERE t1.OrderId = @OrderId
        and t1.Iptal =0
        ORDER BY t1.IslemTarihi DESC;

	
			SELECT TOP 1 
				IslemTarihi AS DeliveryDate,

				DATEADD(DAY, 14, IslemTarihi) AS ReturnDeadline,
	

				CAST(
				CASE 
				WHEN IslemTarihi >= DATEADD(DAY, -14, GETDATE()) THEN 1
				ELSE 0
				END AS BIT
				)
				AS IsReturnable

			FROM [OrderStatus] t1 
			WHERE t1.OrderId = @OrderId
			  AND t1.Iptal = 0 
			  AND t1.StatusCode = 70 -- Teslim Edildi
			ORDER BY t1.IslemTarihi DESC

END

















GO

-- dbo.sp_Order_GetNextStatusForUpdate

IF OBJECT_ID('dbo.sp_Order_GetNextStatusForUpdate', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_GetNextStatusForUpdate]
GO
CREATE   PROCEDURE [dbo].[sp_Order_GetNextStatusForUpdate]
    @OrderId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CurrentStatus INT;

    -- Son statüyü al
    SELECT TOP 1 @CurrentStatus = StatusCode
    FROM OrderStatus
    WHERE OrderId = @OrderId
    and Iptal = 0
    ORDER BY IslemTarihi DESC;

    -- Eğer hiç statü yoksa çık
    IF @CurrentStatus IS NULL
    BEGIN
        SELECT NULL AS Code, NULL AS Aciklama;
        RETURN;
    END

    -- Geçilebilecek statüleri getir
    SELECT 
        s.Code,
        s.Aciklama
    FROM OrderStatusTransition t
    INNER JOIN Status s ON s.Code = t.NextStatus
    WHERE t.CurrentStatus = @CurrentStatus
    ORDER BY s.Code;
END


































GO

-- dbo.sp_Order_GetStatusHistory

IF OBJECT_ID('dbo.sp_Order_GetStatusHistory', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_GetStatusHistory]
GO

CREATE   PROCEDURE [dbo].[sp_Order_GetStatusHistory]
 @OrderId INT
 AS
BEGIN
    SET NOCOUNT ON;

    SELECT  t1.[StatusCode] AS OrderStatusCode, t1.IslemTarihi,t2.Aciklama,t3.FirstName + ' ' + t3.LastName AS UserNameSurname
    FROM [OrderStatus] t1
    LEFT OUTER JOIN [Status] t2 on t1.StatusCode = t2.Code
    LEFT OUTER JOIN [User] t3 on t1.IslemUserid = t3.Id
    WHERE t1.OrderId = @OrderId
    UNION ALL
    SELECT  t1.[StatusCode] AS OrderStatusCode,t1.IptalTarihi,t2.Aciklama + ' (Statü geri alındı.)' , t3.FirstName + ' ' + t3.LastName AS UserNameSurname
    FROM [OrderStatus] t1
    LEFT OUTER JOIN [Status] t2 on t1.StatusCode = t2.Code
    LEFT OUTER JOIN [User] t3 on t1.IptalUserid = t3.Id
    WHERE t1.OrderId = @OrderId and t1.Iptal = 1
    Order by IslemTarihi ASC
END



































GO

-- dbo.sp_Order_GetStatusProcess

IF OBJECT_ID('dbo.sp_Order_GetStatusProcess', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_GetStatusProcess]
GO
CREATE   PROCEDURE [dbo].[sp_Order_GetStatusProcess]
 @OrderId INT
 AS
BEGIN
    SET NOCOUNT ON;

        DECLARE @IptalStatusCode INT = 80;

        WITH StatusCTE AS (
            SELECT
                Faz =
                    CASE
                        WHEN t1.Code <> @IptalStatusCode AND t2.Id IS NOT NULL THEN '01_COMPLETED'
                        WHEN t1.Code = @IptalStatusCode AND t2.Id IS NOT NULL THEN '02_CANCELLED'
                        WHEN t1.Code <> @IptalStatusCode AND t2.Id IS  NULL THEN '03_NOTCOMPLETED'
                        WHEN t1.Code = @IptalStatusCode AND t2.Id IS  NULL THEN 'NA'
                    END,
                t1.Code,
                t1.Aciklama,
                t2.Id as OrderStatusId,
                ISNULL(t2.IslemTarihi,'') IslemTarihi,
                ISNULL(t3.FirstName + ' ' + t3.LastName,'') AS UserNameSurname
            FROM [Status] t1
            LEFT JOIN OrderStatus t2  
                ON t1.Code = t2.StatusCode  
               AND t2.OrderId = @OrderId  
               AND t2.Iptal = 0
            LEFT OUTER JOIN [User] t3 
                ON t2.IslemUserid = t3.Id
        )
        SELECT 
              CONVERT(int,ROW_NUMBER() OVER (ORDER BY Faz, Code)) AS RowOrderNo,  
                *,
               CASE 
                   WHEN IslemTarihi IS NOT NULL 
                        AND IslemTarihi = (SELECT MAX(IslemTarihi) 
                                           FROM StatusCTE 
                                           WHERE IslemTarihi IS NOT NULL)
                   THEN Convert(bit,'True')
                   ELSE Convert(bit,'False')
               END AS IsLast,
               CASE
                WHEN OrderStatusId IS NOT NULL
                                   THEN Convert(bit,'True')
                                   ELSE Convert(bit,'False')
                                   END AS IsCompleted
        FROM StatusCTE
        WHERE Faz <> 'NA'
        ORDER BY Faz, Code;

END



































GO

-- dbo.sp_Order_ListAll

IF OBJECT_ID('dbo.sp_Order_ListAll', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_ListAll]
GO
CREATE PROCEDURE [dbo].[sp_Order_ListAll]
AS
BEGIN
    SET NOCOUNT ON;

SELECT
    oh.Id,
    oh.OrderDate,
    oh.CargoAmount,
    ISNULL(SUM(od.LineTotal),0) AS ProductTotal,
    ISNULL(CargoAmount,0) AS CargoAmount,
    ISNULL(SUM(od.LineTotal),0) + oh.CargoAmount AS GrandTotal,
    os.LastStatusCode AS OrderStatusCode,
    os.LastStatusAciklama AS OrderStatus,
    oh.UserId,
    oh.CurrencyCode,
    us.FirstName,
    us.LastName,
    us.Email
FROM OrderHeader oh
LEFT OUTER JOIN OrderDetail od ON oh.Id = od.OrderId
LEFT OUTER JOIN [User] us ON oh.UserId = us.Id

OUTER APPLY (
    SELECT TOP 1 t2.Aciklama AS LastStatusAciklama ,t2.Code AS LastStatusCode
    FROM OrderStatus t1
    LEFT JOIN Status t2 ON t1.StatusCode = t2.Code
    WHERE t1.OrderId = oh.Id
    AND Iptal = 0
    ORDER BY t1.IslemTarihi DESC
) os


GROUP BY
    oh.Id,
    oh.OrderDate,
    oh.CargoAmount,
    os.LastStatusCode,
    os.LastStatusAciklama,
    oh.UserId,
    oh.CurrencyCode,
    us.FirstName,
    us.LastName,
    us.Email

ORDER BY oh.OrderDate DESC;



END











































GO

-- dbo.sp_Order_ListByUserId

IF OBJECT_ID('dbo.sp_Order_ListByUserId', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_ListByUserId]
GO



CREATE PROCEDURE [dbo].[sp_Order_ListByUserId]
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

SELECT
    oh.Id,
    oh.OrderDate,
    ISNULL(SUM(od.LineTotal),0) AS ProductTotal,
    ISNULL(CargoAmount,0) AS CargoAmount,
    ISNULL(SUM(od.LineTotal),0) + oh.CargoAmount AS GrandTotal,
    os.LastStatusCode AS OrderStatusCode,
    os.LastStatusAciklama AS OrderStatus,
	oh.CurrencyCode
FROM OrderHeader oh
LEFT OUTER JOIN OrderDetail od ON oh.Id = od.OrderId

OUTER APPLY (
    SELECT TOP 1 t2.Aciklama AS LastStatusAciklama,t2.Code AS LastStatusCode
    FROM OrderStatus t1
    LEFT JOIN Status t2 ON t1.StatusCode = t2.Code
    WHERE t1.OrderId = oh.Id
    and t1.Iptal =0
    ORDER BY t1.IslemTarihi DESC
) os

WHERE oh.UserId = @UserId

GROUP BY
    oh.Id,
    oh.OrderDate,
    oh.CargoAmount,
    os.LastStatusCode,
    os.LastStatusAciklama,
	oh.CurrencyCode
    

ORDER BY oh.OrderDate DESC;





END










































GO

-- dbo.sp_Order_UpdateStatus

IF OBJECT_ID('dbo.sp_Order_UpdateStatus', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Order_UpdateStatus]
GO
CREATE   PROCEDURE [dbo].[sp_Order_UpdateStatus]
    @OrderId INT,
    @NewStatusCode INT,
    @UserId INT
AS
BEGIN

    DECLARE @CurrentStatus INT;

    -- Son statüyü al
    SELECT TOP 1 @CurrentStatus = StatusCode
    FROM OrderStatus
    WHERE OrderId = @OrderId
    and Iptal = 0
    ORDER BY IslemTarihi DESC;

    IF (@CurrentStatus = @NewStatusCode )
    BEGIN
       SELECT 0 AS RESULT
    END
    ELSE
    BEGIN
        INSERT INTO OrderStatus (OrderId, StatusCode, IslemTarihi,IslemUserid,Iptal)
        VALUES (@OrderId, @NewStatusCode, GETDATE(),@UserId,0)

        SELECT 1 AS RESULT
    END

END



































GO

-- dbo.sp_Potansiyel_Delete

IF OBJECT_ID('dbo.sp_Potansiyel_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Potansiyel_Delete]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-25 22:37:10
-- Generated at (UTC): 2026-01-25 19:37:10
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Potansiyel_Delete]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Potansiyel]
    WHERE [Id] = @Id;
END











































GO

-- dbo.sp_Potansiyel_DeleteSoft

IF OBJECT_ID('dbo.sp_Potansiyel_DeleteSoft', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Potansiyel_DeleteSoft]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-25 22:37:10
-- Generated at (UTC): 2026-01-25 19:37:10
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Potansiyel_DeleteSoft]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Potansiyel]
    SET [IsActive] = 0
    WHERE [Id] = @Id;
END











































GO

-- dbo.sp_Potansiyel_GetById

IF OBJECT_ID('dbo.sp_Potansiyel_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Potansiyel_GetById]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-25 22:37:10
-- Generated at (UTC): 2026-01-25 19:37:10
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Potansiyel_GetById]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM [dbo].[Potansiyel]
    WHERE [Id] = @Id
      AND IsActive = 1
END











































GO

-- dbo.sp_Potansiyel_Insert

IF OBJECT_ID('dbo.sp_Potansiyel_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Potansiyel_Insert]
GO
-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-25 22:37:10
-- Generated at (UTC): 2026-01-25 19:37:10
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Potansiyel_Insert]
    @Name nvarchar(50),
    @SurName nvarchar(50),
    @KnownName nvarchar(50),
    @Email nvarchar(100),
    @PhoneNumber nvarchar(50),
    @Adress int,
    @tarih date = NULL,
    @kayıttarihi datetime = NULL,
    @saat time = NULL,
    @satir nvarchar(10) = NULL,
    @max nvarchar(MAX) = NULL,
    @resim image = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Potansiyel]
    ([Name], [SurName], [KnownName], [Email], [PhoneNumber], [IsActive], [Adress], [tarih], [kayıttarihi], [saat], [satir], [max], [resim])
    VALUES
    (@Name, @SurName, @KnownName, @Email, @PhoneNumber, 1, @Adress, @tarih, @kayıttarihi, @saat, @satir, @max, @resim);

    SELECT SCOPE_IDENTITY() AS NewId;
END











































GO

-- dbo.sp_Potansiyel_List

IF OBJECT_ID('dbo.sp_Potansiyel_List', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Potansiyel_List]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-25 22:37:10
-- Generated at (UTC): 2026-01-25 19:37:10
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Potansiyel_List]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM [dbo].[Potansiyel]
    WHERE IsActive = 1
END











































GO

-- dbo.sp_Potansiyel_PagedList

IF OBJECT_ID('dbo.sp_Potansiyel_PagedList', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Potansiyel_PagedList]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-25 22:37:10
-- Generated at (UTC): 2026-01-25 19:37:10
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Potansiyel_PagedList]
    @Page INT,
    @PageSize INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM [dbo].[Potansiyel]
    WHERE IsActive = 1
    ORDER BY [Id] DESC
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(1) AS TotalCount
    FROM [dbo].[Potansiyel]
    WHERE IsActive = 1
END












































GO

-- dbo.sp_Potansiyel_Update

IF OBJECT_ID('dbo.sp_Potansiyel_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Potansiyel_Update]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-01-25 22:37:10
-- Generated at (UTC): 2026-01-25 19:37:10
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Potansiyel_Update]
    @Id int,
    @Name nvarchar(50),
    @SurName nvarchar(50),
    @KnownName nvarchar(50),
    @Email nvarchar(100),
    @PhoneNumber nvarchar(50),
    @Adress int,
    @tarih date = NULL,
    @kayıttarihi datetime = NULL,
    @saat time = NULL,
    @satir nvarchar(10) = NULL,
    @max nvarchar(MAX) = NULL,
    @resim image = NULL
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Potansiyel]
    SET
        [Name] = @Name,
        [SurName] = @SurName,
        [KnownName] = @KnownName,
        [Email] = @Email,
        [PhoneNumber] = @PhoneNumber,
        [Adress] = @Adress,
        [tarih] = @tarih,
        [kayıttarihi] = @kayıttarihi,
        [saat] = @saat,
        [satir] = @satir,
        [max] = @max,
        [resim] = @resim
    WHERE [Id] = @Id;
END











































GO

-- dbo.sp_Product_Delete

IF OBJECT_ID('dbo.sp_Product_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_Delete]
GO



CREATE PROCEDURE [dbo].[sp_Product_Delete]
    @Id INT
AS
BEGIN
    DELETE FROM Product
    WHERE Id = @Id

    SELECT @@ROWCOUNT
END

















































GO

-- dbo.sp_Product_GetById

IF OBJECT_ID('dbo.sp_Product_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_GetById]
GO


CREATE PROCEDURE [dbo].[sp_Product_GetById]
    @Id INT
AS
BEGIN
    SELECT 
    t1.Id,t1.ProductCode,t1.ProductName,t1.ProductDesc,
    t1.UnitPrice,t1.CurrencyId,t1.AvailableForSale,t1.StockAmount,t1.DisplayOrderNo,
    t2.Code AS CurrencyCode, t2.Symbol AS CurrencySymbol
    FROM [dbo].[Product] t1
    LEFT OUTER JOIN	 [dbo].[Currency] t2 ON t1.CurrencyId = t2.Id 
    WHERE t1.Id = @Id
END
















































GO

-- dbo.sp_Product_InfoById

IF OBJECT_ID('dbo.sp_Product_InfoById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_InfoById]
GO
CREATE PROCEDURE [dbo].[sp_Product_InfoById]
    @Id INT
AS
BEGIN
    -- 🔹 Product info
    SELECT 
        t1.Id,
        t1.ProductCode,
        t1.ProductName,
        t1.ProductDesc,
        t1.UnitPrice,
        t1.CurrencyId,
        t1.AvailableForSale,
		t1.StockAmount,
        t1.DisplayOrderNo,
        t2.Code AS CurrencyCode,
        t2.Symbol AS CurrencySymbol
    FROM [dbo].[Product] t1
    LEFT JOIN [dbo].[Currency] t2 ON t1.CurrencyId = t2.Id
    WHERE t1.Id = @Id;

    -- 🔥 Kategoriler (çoklu)
    SELECT CategoryId
    FROM ProductCategory
    WHERE ProductId = @Id;
END








GO

-- dbo.sp_Product_Insert

IF OBJECT_ID('dbo.sp_Product_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_Insert]
GO


CREATE PROCEDURE [dbo].[sp_Product_Insert]
(
    @ProductCode NVARCHAR(50),
    @ProductName NVARCHAR(255),
    @ProductDesc NVARCHAR(MAX),
    @UnitPrice DECIMAL(9,2),
    @CurrencyId INT,
	@StockAmount INT,
    @AvailableForSale BIT
)
AS
BEGIN

    DECLARE @DisplayOrderNo INT
    SELECT @DisplayOrderNo = ISNULL((SELECT MAX(DisplayOrderNo) FROM Product), 0) + 1
    
    INSERT INTO Product
    (
        ProductCode, ProductName, ProductDesc,
         UnitPrice, CurrencyId, AvailableForSale, StockAmount,DisplayOrderNo
    )
    VALUES
    (
        @ProductCode, @ProductName, @ProductDesc,
         @UnitPrice, @CurrencyId, @AvailableForSale,@StockAmount,@DisplayOrderNo
    )

    SELECT SCOPE_IDENTITY()
END



















































GO

-- dbo.sp_Product_List

IF OBJECT_ID('dbo.sp_Product_List', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_List]
GO

CREATE PROCEDURE [dbo].[sp_Product_List]
AS
BEGIN
    SELECT 
        t1.Id,
        t1.ProductCode,
        t1.ProductName,
        t1.ProductDesc,
        t1.UnitPrice,
        t1.CurrencyId,
        t1.AvailableForSale,
		t1.StockAmount,
        t2.Code AS CurrencyCode,
        t2.Symbol AS CurrencySymbol,
        ISNULL(t3.ImagePath,'') MainImagePath,
        ISNULL(img.ImageCount, 0) AS ImageCount,
        t1.DisplayOrderNo
    FROM Product t1
    LEFT OUTER JOIN Currency t2	ON t1.CurrencyId = t2.Id
    LEFT OUTER JOIN ProductImage t3 ON t1.Id = t3.ProductId and t3.IsMain=1
    LEFT OUTER JOIN (
    SELECT ProductId, COUNT(*) AS ImageCount
    FROM ProductImage
    GROUP BY ProductId
    ) img ON img.ProductId = t1.Id

    ORDER BY DisplayOrderNo ASC
END

















































GO

-- dbo.sp_Product_ListForHomePage

IF OBJECT_ID('dbo.sp_Product_ListForHomePage', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_ListForHomePage]
GO

CREATE PROCEDURE [dbo].[sp_Product_ListForHomePage]
@CategoryId int =0
AS
BEGIN
    SELECT 
        t1.Id,
        t1.ProductCode,
        t1.ProductName,
        t1.ProductDesc,
        t1.UnitPrice,
        t1.CurrencyId,
        t1.AvailableForSale,
		t1.StockAmount,
        t2.Code AS CurrencyCode,
        t2.Symbol AS CurrencySymbol,
        t3.ImagePath MainImagePath
    FROM Product t1
    LEFT OUTER JOIN Currency t2	ON t1.CurrencyId = t2.Id
    LEFT OUTER JOIN ProductImage t3 ON t1.Id = t3.ProductId and t3.IsMain=1
    WHERE
    t1.AvailableForSale =1
    and 
    t3.ImagePath IS NOT NULL
	and 
	(t1.Id IN (Select ProductId From ProductCategory where CategoryId = @CategoryId) OR  @CategoryId = 0)
    ORDER BY DisplayOrderNo ASC
END




GO

-- dbo.sp_Product_SaveCategories

IF OBJECT_ID('dbo.sp_Product_SaveCategories', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_SaveCategories]
GO

CREATE PROCEDURE [dbo].[sp_Product_SaveCategories]
    @ProductId INT,
    @CategoryJson NVARCHAR(MAX)
AS
BEGIN
	DELETE ProductCategory WHERE ProductId = @ProductId

    INSERT INTO ProductCategory (ProductId, CategoryId)
    SELECT @ProductId, value
    FROM OPENJSON(@CategoryJson)
END








GO

-- dbo.sp_Product_SwapOrder

IF OBJECT_ID('dbo.sp_Product_SwapOrder', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_SwapOrder]
GO
CREATE PROCEDURE [dbo].[sp_Product_SwapOrder]
(
    @ProductId1 INT,
    @ProductId2 INT
)
AS
BEGIN
    DECLARE @Order1 INT, @Order2 INT

    SELECT @Order1 = DisplayOrderNo FROM Product WHERE Id = @ProductId1
    SELECT @Order2 = DisplayOrderNo FROM Product WHERE Id = @ProductId2

    UPDATE Product SET DisplayOrderNo = @Order2 WHERE Id = @ProductId1
    UPDATE Product SET DisplayOrderNo = @Order1 WHERE Id = @ProductId2
END

















































GO

-- dbo.sp_Product_Update

IF OBJECT_ID('dbo.sp_Product_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_Update]
GO


CREATE PROCEDURE [dbo].[sp_Product_Update]
(
    @Id INT,
    @ProductCode NVARCHAR(50),
    @ProductName NVARCHAR(255),
    @ProductDesc NVARCHAR(MAX),
    @UnitPrice DECIMAL(9,2),
    @CurrencyId INT,
    @StockAmount INT,
    @AvailableForSale BIT
)
AS
BEGIN
    UPDATE Product
    SET
        ProductCode = @ProductCode,
        ProductName = @ProductName,
        ProductDesc = @ProductDesc,
        UnitPrice = @UnitPrice,
        CurrencyId = @CurrencyId,
        AvailableForSale = @AvailableForSale,
		StockAmount  = @StockAmount
    WHERE Id = @Id

    SELECT @@ROWCOUNT
END



















































GO

-- dbo.sp_Product_UpdateDisplayOrder

IF OBJECT_ID('dbo.sp_Product_UpdateDisplayOrder', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Product_UpdateDisplayOrder]
GO
CREATE PROCEDURE [dbo].[sp_Product_UpdateDisplayOrder]
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- JSON -> temp table
    SELECT 
        Id,
        DisplayOrderNo
    INTO #TmpOrder
    FROM OPENJSON(@JsonData)
    WITH (
        Id INT '$.Id',
        DisplayOrderNo INT '$.DisplayOrderNo'
    )
BEGIN TRY
    BEGIN TRAN

    UPDATE p
    SET p.DisplayOrderNo = t.DisplayOrderNo
    FROM Product p
    INNER JOIN #TmpOrder t ON p.Id = t.Id

    COMMIT TRAN

END TRY
BEGIN CATCH
    ROLLBACK TRAN
    THROW
END CATCH
END

















































GO

-- dbo.sp_ProductCategory_Delete

IF OBJECT_ID('dbo.sp_ProductCategory_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductCategory_Delete]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-04-21 14:26:25
-- Generated at (UTC): 2026-04-21 11:26:25
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_ProductCategory_Delete]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[ProductCategory]
    WHERE [Id] = @Id;
END










GO

-- dbo.sp_ProductCategory_GetById

IF OBJECT_ID('dbo.sp_ProductCategory_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductCategory_GetById]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-04-21 14:26:25
-- Generated at (UTC): 2026-04-21 11:26:25
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_ProductCategory_GetById]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,ProductId,CategoryId
    FROM [dbo].[ProductCategory]
    WHERE [Id] = @Id
END










GO

-- dbo.sp_ProductCategory_Insert

IF OBJECT_ID('dbo.sp_ProductCategory_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductCategory_Insert]
GO
-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-04-21 14:26:25
-- Generated at (UTC): 2026-04-21 11:26:25
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_ProductCategory_Insert]
    @ProductId int,
    @CategoryId int
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[ProductCategory]
    ([ProductId], [CategoryId])
    VALUES
    (@ProductId, @CategoryId);

    SELECT SCOPE_IDENTITY() AS NewId;
END










GO

-- dbo.sp_ProductCategory_List

IF OBJECT_ID('dbo.sp_ProductCategory_List', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductCategory_List]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-04-21 14:26:25
-- Generated at (UTC): 2026-04-21 11:26:25
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_ProductCategory_List]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,ProductId,CategoryId
    FROM [dbo].[ProductCategory]
END










GO

-- dbo.sp_ProductCategory_PagedList

IF OBJECT_ID('dbo.sp_ProductCategory_PagedList', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductCategory_PagedList]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-04-21 14:26:25
-- Generated at (UTC): 2026-04-21 11:26:25
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_ProductCategory_PagedList]
    @Page INT,
    @PageSize INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,ProductId,CategoryId
    FROM [dbo].[ProductCategory]
    ORDER BY [Id] DESC
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(1) AS TotalCount
    FROM [dbo].[ProductCategory]
END











GO

-- dbo.sp_ProductCategory_Update

IF OBJECT_ID('dbo.sp_ProductCategory_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductCategory_Update]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-04-21 14:26:25
-- Generated at (UTC): 2026-04-21 11:26:25
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_ProductCategory_Update]
    @Id int,
    @ProductId int,
    @CategoryId int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[ProductCategory]
    SET
        [ProductId] = @ProductId,
        [CategoryId] = @CategoryId
    WHERE [Id] = @Id;
END










GO

-- dbo.sp_ProductImage_Delete

IF OBJECT_ID('dbo.sp_ProductImage_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductImage_Delete]
GO
CREATE PROCEDURE [dbo].[sp_ProductImage_Delete]
    @Id INT
AS
BEGIN
    DELETE FROM ProductImage WHERE Id = @Id
    SELECT @@ROWCOUNT
END

















































GO

-- dbo.sp_ProductImage_GetById

IF OBJECT_ID('dbo.sp_ProductImage_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductImage_GetById]
GO
CREATE PROCEDURE [dbo].[sp_ProductImage_GetById]
    @Id INT
AS
BEGIN
    SELECT Id,ProductId,ImagePath,IsMain,DisplayOrder FROM ProductImage WHERE Id = @Id

END



GO

-- dbo.sp_ProductImage_Insert

IF OBJECT_ID('dbo.sp_ProductImage_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductImage_Insert]
GO
CREATE PROCEDURE [dbo].[sp_ProductImage_Insert]
    @ProductId INT,
    @ImagePath NVARCHAR(255),
    @IsMain BIT,
    @DisplayOrder INT
AS
BEGIN
    INSERT INTO ProductImage
    (ProductId, ImagePath, IsMain, DisplayOrder)
    VALUES
    (@ProductId, @ImagePath, @IsMain, @DisplayOrder)

    SELECT SCOPE_IDENTITY()
END

















































GO

-- dbo.sp_ProductImage_ListByProductId

IF OBJECT_ID('dbo.sp_ProductImage_ListByProductId', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductImage_ListByProductId]
GO
CREATE PROCEDURE [dbo].[sp_ProductImage_ListByProductId]
    @ProductId INT
AS
BEGIN
    SELECT
        Id,
        ProductId,
        ImagePath,
        IsMain,
        DisplayOrder
    FROM ProductImage
    WHERE ProductId = @ProductId
    ORDER BY DisplayOrder
END

















































GO

-- dbo.sp_ProductImage_SetMain

IF OBJECT_ID('dbo.sp_ProductImage_SetMain', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductImage_SetMain]
GO
CREATE PROCEDURE [dbo].[sp_ProductImage_SetMain]
    @ProductId INT,
    @ImageId INT
AS
BEGIN
    UPDATE ProductImage
    SET IsMain = 0
    WHERE ProductId = @ProductId

    UPDATE ProductImage
    SET IsMain = 1
    WHERE Id = @ImageId
END

















































GO

-- dbo.sp_ProductImage_Update

IF OBJECT_ID('dbo.sp_ProductImage_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ProductImage_Update]
GO
CREATE PROCEDURE [dbo].[sp_ProductImage_Update]
    @Id INT,
    @IsMain BIT,
    @DisplayOrder INT
AS
BEGIN
    UPDATE ProductImage
    SET
        IsMain = @IsMain,
        DisplayOrder = @DisplayOrder
    WHERE Id = @Id

    SELECT @@ROWCOUNT
END

















































GO

-- dbo.sp_Reason_Delete

IF OBJECT_ID('dbo.sp_Reason_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Reason_Delete]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-03-29 20:43:36
-- Generated at (UTC): 2026-03-29 17:43:36
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Reason_Delete]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Reason]
    WHERE [Id] = @Id;
END



























GO

-- dbo.sp_Reason_DeleteSoft

IF OBJECT_ID('dbo.sp_Reason_DeleteSoft', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Reason_DeleteSoft]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-03-29 20:43:36
-- Generated at (UTC): 2026-03-29 17:43:36
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Reason_DeleteSoft]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Reason]
    SET [IsActive] = 0
    WHERE [Id] = @Id;
END



























GO

-- dbo.sp_Reason_GetById

IF OBJECT_ID('dbo.sp_Reason_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Reason_GetById]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-03-29 20:43:36
-- Generated at (UTC): 2026-03-29 17:43:36
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Reason_GetById]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,Reasondesc,IsCustom
    FROM [dbo].[Reason]
    WHERE [Id] = @Id
      AND IsActive = 1
END



























GO

-- dbo.sp_Reason_Insert

IF OBJECT_ID('dbo.sp_Reason_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Reason_Insert]
GO
-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-03-29 20:43:36
-- Generated at (UTC): 2026-03-29 17:43:36
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Reason_Insert]
    @Reasondesc nvarchar(100),
    @IsCustom bit = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Reason]
    ([Reasondesc], [IsActive], [IsCustom])
    VALUES
    (@Reasondesc, 1, @IsCustom);

    SELECT SCOPE_IDENTITY() AS NewId;
END



























GO

-- dbo.sp_Reason_List

IF OBJECT_ID('dbo.sp_Reason_List', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Reason_List]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-03-29 20:43:36
-- Generated at (UTC): 2026-03-29 17:43:36
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Reason_List]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,Reasondesc,IsCustom
    FROM [dbo].[Reason]
    WHERE IsActive = 1
END



























GO

-- dbo.sp_Reason_PagedList

IF OBJECT_ID('dbo.sp_Reason_PagedList', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Reason_PagedList]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-03-29 20:43:36
-- Generated at (UTC): 2026-03-29 17:43:36
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Reason_PagedList]
    @Page INT,
    @PageSize INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,Reasondesc,IsCustom
    FROM [dbo].[Reason]
    WHERE IsActive = 1
    ORDER BY [Id] DESC
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(1) AS TotalCount
    FROM [dbo].[Reason]
    WHERE IsActive = 1
END




























GO

-- dbo.sp_Reason_Update

IF OBJECT_ID('dbo.sp_Reason_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Reason_Update]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-03-29 20:43:36
-- Generated at (UTC): 2026-03-29 17:43:36
-- Machine: DESKTOP-IITN2G2
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Reason_Update]
    @Id int,
    @Reasondesc nvarchar(100),
    @IsCustom bit = NULL
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Reason]
    SET
        [Reasondesc] = @Reasondesc,
        [IsCustom] = @IsCustom
    WHERE [Id] = @Id;
END



























GO

-- dbo.sp_Return_Cancel

IF OBJECT_ID('dbo.sp_Return_Cancel', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Return_Cancel]
GO
CREATE PROCEDURE [dbo].[sp_Return_Cancel]
(
    @ReturnHeaderId INT,
    @UserId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @LastStatusForReturnCode INT;

    SELECT TOP 1 @LastStatusForReturnCode = StatusForReturnCode
    FROM ReturnHeaderStatus
    WHERE ReturnHeaderId = @ReturnHeaderId
      AND Iptal = 0
    ORDER BY IslemTarihi DESC;

    -- 1️⃣ Kayıt var mı?
    IF NOT EXISTS (
        SELECT 1 
        FROM ReturnHeader 
        WHERE Id = @ReturnHeaderId 
          AND UserId = @UserId 
    )
    BEGIN
        SELECT -1 AS Result, N'İade talebi bulunamadı veya iade edilemez.' AS Message;
        RETURN;
    END

    -- 2️⃣ Status kontrolü (sadece 110 İade Kargosu Bekleniyor ise iptal edilebilir. 110 harici iptal edilemez.)
    IF ISNULL(@LastStatusForReturnCode,0) <> 110
    BEGIN
        SELECT -1 AS Result, N'Bu durumda iade iptal edilemez.' AS Message;
        RETURN;
    END

    -- 3️⃣ Yeni status ekle
    INSERT INTO [dbo].[ReturnHeaderStatus] 
    (
        OrderId,
        ReturnHeaderId,
        StatusForReturnCode,
        IslemTarihi,
        IslemUserid,
        Iptal,
        IptalTarihi,
        IptalUserid
    )
    SELECT 
        OrderId,
        Id,
        180, -- iptal statusu
        GETDATE(),
        @UserId,
        0,
        NULL,
        NULL
    FROM [dbo].[ReturnHeader] 
    WHERE Id = @ReturnHeaderId;

    -- 4️⃣ SUCCESS
    SELECT 
        @ReturnHeaderId AS Result, 
        CONVERT(NVARCHAR(10),@ReturnHeaderId) + N' Nolu iade talebi iptal edildi.' AS [Message];

END






















GO

-- dbo.sp_Return_Create

IF OBJECT_ID('dbo.sp_Return_Create', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Return_Create]
GO
CREATE   PROCEDURE [dbo].[sp_Return_Create]
(
    @OrderId INT,
    @UserId INT,
	@ReasonId INT,
    @ReasonDesc NVARCHAR(500),
    @Items NVARCHAR(MAX), -- JSON
	@BankName NVARCHAR(500),
	@IBAN NVARCHAR(500),
	@AccountHolderName NVARCHAR(500)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- 1️⃣ Sipariş kontrolü (user + status)
    IF NOT EXISTS (
        SELECT 1 
        FROM OrderHeader 
        WHERE Id = @OrderId 
          AND UserId = @UserId
 
    )
    BEGIN
        SELECT -1 AS Result, N'Sipariş bulunamadı veya iade edilemez.' AS Message;
        RETURN;
    END

    -- 2️⃣ En az 1 ürün seçilmiş mi
    IF NOT EXISTS (
        SELECT 1
        FROM OPENJSON(@Items)
        WITH (
            OrderDetailId INT,
            ReturnQuantity INT
        )
        WHERE ReturnQuantity > 0
    )
    BEGIN
        SELECT -2 AS Result, N'İade edilecek ürün seçmelisiniz.' AS Message;
        RETURN;
    END

    -- 3️⃣ Quantity kontrol (EN KRİTİK NOKTA)
    IF EXISTS (
        SELECT 1
        FROM OPENJSON(@Items)
        WITH (
            OrderDetailId INT,
            ReturnQuantity INT
        ) j
        INNER JOIN OrderDetail od ON od.Id = j.OrderDetailId
        LEFT JOIN (
            SELECT OrderDetailId, SUM(ReturnQuantity) TotalReturned
            FROM [vReturnDetail]
			WHERE LastStatus <> 180
            GROUP BY OrderDetailId
        ) r ON r.OrderDetailId = od.Id
        WHERE j.ReturnQuantity + ISNULL(r.TotalReturned,0) > od.Quantity
    )
    BEGIN
        SELECT -3 AS Result, N'İade miktarı sipariş miktarını aşıyor.' AS Message;
        RETURN;
    END

    -- 4️⃣ HEADER INSERT
    DECLARE @ReturnId INT;

    INSERT INTO ReturnHeader (UserId, ReturnRequestDate, OrderId, ReasonId,ReasonDesc,BankName,IBAN,AccountHolderName)
    VALUES (@UserId, GETDATE(), @OrderId, @ReasonId, @ReasonDesc,@BankName,@IBAN,@AccountHolderName);

    SET @ReturnId = SCOPE_IDENTITY();


	INSERT INTO [dbo].[ReturnHeaderStatus]
	(
		[OrderId],
		[ReturnHeaderId],
		[StatusForReturnCode],
		[IslemTarihi],
		[IslemUserid],
		[Iptal],
		[IptalTarihi],
		[IptalUserid]
	)
	VALUES
	(
		@OrderId,
		@ReturnId,
		110,			  -- 110 İade kargosu bekleniyor
		GETDATE(), 
		@UserId,          -- IslemUserid
		0,                -- Iptal (0 = aktif, 1 = iptal)
		NULL,             -- IptalTarihi
		NULL              -- IptalUserid
	);



    -- 5️⃣ DETAIL INSERT
    INSERT INTO ReturnDetail
    (
        ReturnId,
        OrderDetailId,
        ProductId,
        ReturnUnitPrice,
        ReturnQuantity,
		ReturnLineTotal  
    )
    SELECT
        @ReturnId,
        j.OrderDetailId,
        od.ProductId,
        od.UnitPrice,
        j.ReturnQuantity,
		od.UnitPrice * j.ReturnQuantity
    FROM OPENJSON(@Items)
    WITH (
        OrderDetailId INT,
        ReturnQuantity INT
    ) j
    INNER JOIN OrderDetail od ON od.Id = j.OrderDetailId
    WHERE j.ReturnQuantity > 0;

    -- 6️⃣ SUCCESS
    SELECT @ReturnId AS Result, N'' + CONVERT(NVARCHAR(10),@ReturnId) + ' Nolu iade talebi oluşturuldu.' AS Message;

END
































GO

-- dbo.sp_Return_GetByOrderId

IF OBJECT_ID('dbo.sp_Return_GetByOrderId', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Return_GetByOrderId]
GO
CREATE   PROCEDURE [dbo].[sp_Return_GetByOrderId]
    @OrderId INT, @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- 1️⃣ HEADER
    SELECT 
        rh.Id,
        rh.UserId,
        rh.ReturnRequestDate,
        rh.OrderId,
		rh.ReasonId,
		re.Reasondesc,
        rh.ReasonDesc As ManuelDescriptionForReason,

		ISNULL(rh.LastStatus,0) AS StatusForReturnCode,
		ISNULL(rh.LastStatusDesc,'') AS StatusForReturnDesc,
		ISNULL(rh.BankName,'') AS BankName,
		ISNULL(rh.IBAN,'') AS IBAN,
		ISNULL(rh.AccountHolderName,'') AS AccountHolderName,
		(SELECT SUM(ReturnLineTotal) FROM ReturnDetail WHERE ReturnId = rh.Id) AS ReturnProductTotal,
        (SELECT SUM(ReturnLineTotal) FROM ReturnDetail WHERE ReturnId = rh.Id) + ISNULL(rh.ReturnCargoAmount,0) AS ReturnGrandTotal,
		 ISNULL(rh.ReturnCargoAmount,0)  AS ReturnCargoAmount,
		 ISNULL(rh.IsFinalReturnForOrder,0)  AS IsFinalReturnForOrder,
		ord.CurrencyCode
    FROM vReturnHeader rh
	LEFT OUTER JOIN Reason re on rh.ReasonId = re.Id
	LEFT OUTER JOIN OrderHeader ord on rh.OrderId = ord.Id
    WHERE rh.OrderId = @OrderId AND rh.UserId =@UserId
		and rh.LastStatus <> 180
    ORDER BY rh.ReturnRequestDate DESC;


    -- 2️⃣ DETAIL + OrderDetail JOIN
    SELECT 
        rd.Id,
        rd.ReturnId,
        rd.OrderDetailId,
        rd.ProductId,
        rd.ReturnUnitPrice,
        rd.ReturnQuantity,
		rd.ReturnLineTotal,

        -- OrderDetail bilgileri
        od.OrderId,
        od.ProductCode,
        od.ProductName,
        od.ProductDesc,
        od.UnitPrice AS OrderUnitPrice,
        od.Quantity,
        od.LineTotal,
        od.DisplayNo,
	    pr.ImagePath,
		oh.CurrencyCode

    FROM
	vReturnHeader rh 
	LEFT OUTER JOIN ReturnDetail rd ON rh.Id = rd.ReturnId
    LEFT OUTER JOIN OrderDetail od ON od.Id = rd.OrderDetailId
	LEFT OUTER JOIN ProductImage pr on od.ProductId = pr.ProductId  and pr.IsMain =1
	LEFT OUTER JOIN OrderHeader oh on od.OrderId = oh.Id


    WHERE rh.OrderId = @OrderId AND rh.UserId =@UserId
	and rh.LastStatus <> 180
    ORDER BY rd.ReturnId, od.DisplayNo;

END



























GO

-- dbo.sp_Return_UpdateReturnCargoAmount

IF OBJECT_ID('dbo.sp_Return_UpdateReturnCargoAmount', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Return_UpdateReturnCargoAmount]
GO
CREATE PROCEDURE [dbo].[sp_Return_UpdateReturnCargoAmount]
    @ReturnHeaderId INT,
    @IsFinalReturnForOrder BIT
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @OrderId int

	SELECT @OrderId =OrderId 
	FROM ReturnHeader 
	WHERE Id = @ReturnHeaderId

    IF (@IsFinalReturnForOrder = 1)
    BEGIN

		IF(SELECT COUNT(*) FROM vReturnHeader where  
		OrderId = @OrderId and LastStatus <> 180 and IsFinalReturnForOrder = 1 and
		ReturnCargoAmount > 0
		) > 0
		-- Daha Önce Cargo ücreti işlenmiş FinalReturn var mı?
		BEGIN
			UPDATE ReturnHeader 
			SET ReturnCargoAmount = 0 , IsFinalReturnForOrder = 0
			WHERE Id = @ReturnHeaderId;
		END
		ELSE
		BEGIN
			UPDATE ReturnHeader 
			SET ReturnCargoAmount = 
			(
				SELECT MIN(CargoAmount) 
				FROM OrderHeader 
				WHERE Id = @OrderId
			),
			IsFinalReturnForOrder = 1
			WHERE Id = @ReturnHeaderId;  
		END
    END
    ELSE
    BEGIN
        UPDATE ReturnHeader 
        SET ReturnCargoAmount = 0 ,IsFinalReturnForOrder = 0
        WHERE Id = @ReturnHeaderId;
    END
END
















GO

-- dbo.sp_RoleGetById

IF OBJECT_ID('dbo.sp_RoleGetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_RoleGetById]
GO
CREATE PROCEDURE [dbo].[sp_RoleGetById]
    @RoleId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        Id,
        Name
    FROM [Role]
    WHERE Id = @RoleId;
END

















































GO

-- dbo.sp_ShippingSetting_GetAll

IF OBJECT_ID('dbo.sp_ShippingSetting_GetAll', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ShippingSetting_GetAll]
GO

-- =====================================================================
-- 3) SP: Listele
-- =====================================================================
CREATE PROCEDURE [dbo].[sp_ShippingSetting_GetAll]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, CurrencyCode, CargoAmount, UpdatedAt, UpdatedByUserId
    FROM [dbo].[ShippingSetting]
    ORDER BY CurrencyCode;
END


GO

-- dbo.sp_ShippingSetting_Save

IF OBJECT_ID('dbo.sp_ShippingSetting_Save', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_ShippingSetting_Save]
GO

-- =====================================================================
-- 4) SP: Kaydet (varsa günceller, yoksa ekler)
-- =====================================================================
CREATE PROCEDURE [dbo].[sp_ShippingSetting_Save]
    @CurrencyCode NVARCHAR(10),
    @CargoAmount  DECIMAL(9,2),
    @UserId       INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[ShippingSetting]
    SET CargoAmount = @CargoAmount,
        UpdatedAt = GETDATE(),
        UpdatedByUserId = @UserId
    WHERE CurrencyCode = @CurrencyCode;

    IF @@ROWCOUNT = 0
        INSERT INTO [dbo].[ShippingSetting] (CurrencyCode, CargoAmount, UpdatedAt, UpdatedByUserId)
        VALUES (@CurrencyCode, @CargoAmount, GETDATE(), @UserId);
END


GO

-- dbo.sp_Tasit_Delete

IF OBJECT_ID('dbo.sp_Tasit_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Tasit_Delete]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-19 17:07:06
-- Generated at (UTC): 2026-02-19 14:07:06
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Tasit_Delete]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Tasit]
    WHERE [Id] = @Id;
END




































GO

-- dbo.sp_Tasit_GetById

IF OBJECT_ID('dbo.sp_Tasit_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Tasit_GetById]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-19 17:07:06
-- Generated at (UTC): 2026-02-19 14:07:06
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Tasit_GetById]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,Aciklama,Tipi,PlakaKodu,Sehir
    FROM [dbo].[Tasit]
    WHERE [Id] = @Id
END




































GO

-- dbo.sp_Tasit_Insert

IF OBJECT_ID('dbo.sp_Tasit_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Tasit_Insert]
GO
-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-19 17:07:06
-- Generated at (UTC): 2026-02-19 14:07:06
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Tasit_Insert]
    @Aciklama nvarchar(50),
    @Tipi int,
    @PlakaKodu nvarchar(50),
    @Sehir nvarchar(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Tasit]
    ([Aciklama], [Tipi], [PlakaKodu], [Sehir])
    VALUES
    (@Aciklama, @Tipi, @PlakaKodu, @Sehir);

    SELECT SCOPE_IDENTITY() AS NewId;
END




































GO

-- dbo.sp_Tasit_List

IF OBJECT_ID('dbo.sp_Tasit_List', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Tasit_List]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-19 17:07:06
-- Generated at (UTC): 2026-02-19 14:07:06
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Tasit_List]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,Aciklama,Tipi,PlakaKodu,Sehir
    FROM [dbo].[Tasit]
END




































GO

-- dbo.sp_Tasit_PagedList

IF OBJECT_ID('dbo.sp_Tasit_PagedList', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Tasit_PagedList]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-19 17:07:06
-- Generated at (UTC): 2026-02-19 14:07:06
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Tasit_PagedList]
    @Page INT,
    @PageSize INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id,Aciklama,Tipi,PlakaKodu,Sehir
    FROM [dbo].[Tasit]
    ORDER BY [Id] DESC
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(1) AS TotalCount
    FROM [dbo].[Tasit]
END





































GO

-- dbo.sp_Tasit_Update

IF OBJECT_ID('dbo.sp_Tasit_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_Tasit_Update]
GO

-- <auto-generated>
-- This file is generated. Do not edit manually.
-- Generated at      : 2026-02-19 17:07:06
-- Generated at (UTC): 2026-02-19 14:07:06
-- Machine: YAZILIM3
-- Generator: EntityCreator v1.0
-- Class Name: SpWriter
-- </auto-generated>

CREATE   PROCEDURE [dbo].[sp_Tasit_Update]
    @Id int,
    @Aciklama nvarchar(50),
    @Tipi int,
    @PlakaKodu nvarchar(50),
    @Sehir nvarchar(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Tasit]
    SET
        [Aciklama] = @Aciklama,
        [Tipi] = @Tipi,
        [PlakaKodu] = @PlakaKodu,
        [Sehir] = @Sehir
    WHERE [Id] = @Id;
END




































GO

-- dbo.sp_User_ChangePassword

IF OBJECT_ID('dbo.sp_User_ChangePassword', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_ChangePassword]
GO
CREATE PROCEDURE [dbo].[sp_User_ChangePassword]
    @Id INT,
    @PasswordHashNew NVARCHAR(256)
AS
BEGIN
    UPDATE [User]
    SET
        PasswordHash = @PasswordHashNew
    WHERE Id = @Id
END

















































GO

-- dbo.sp_User_ClearRememberMeToken

IF OBJECT_ID('dbo.sp_User_ClearRememberMeToken', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_ClearRememberMeToken]
GO
CREATE PROCEDURE [dbo].[sp_User_ClearRememberMeToken]
    @Token NVARCHAR(200)
AS
BEGIN

    UPDATE [User] 
    SET 
    RememberMeToken  = NULL,
    RememberMeExpire = NULL
    WHERE RememberMeToken =@Token

END











































GO

-- dbo.sp_User_ConfirmEmail

IF OBJECT_ID('dbo.sp_User_ConfirmEmail', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_ConfirmEmail]
GO
CREATE PROCEDURE [dbo].[sp_User_ConfirmEmail]
    @UserId INT
AS
BEGIN
    UPDATE [User]
    SET 
        IsEmailConfirmed = 1,
        EmailConfirmCode = NULL,
        EmailConfirmCodeExpire = NULL,
        EmailConfirmAttemptCount = 0,
		EmailConfirmLastSentAt = NULL
    WHERE Id = @UserId
END











































GO

-- dbo.sp_User_Delete

IF OBJECT_ID('dbo.sp_User_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_Delete]
GO
CREATE PROCEDURE [dbo].[sp_User_Delete]
    @Id INT
AS
BEGIN
    UPDATE [User]
    SET IsActive = 0
    WHERE Id = @Id
END

















































GO

-- dbo.sp_User_GetByEmail

IF OBJECT_ID('dbo.sp_User_GetByEmail', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_GetByEmail]
GO

-- ---------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[sp_User_GetByEmail]
    @Email NVARCHAR(100)
AS
BEGIN
    SELECT t1.Id,
	t1.FirstName,
	t1.LastName,
	(t1.FirstName + ' ' + t1.LastName) AS FullName,
    (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
	Email,PasswordHash,PhoneNumber,BirthDate,IsActive,t1.RoleId, t2.Name RoleName,
    t1.IsEmailConfirmed,
	t1.EmailConfirmCode,
	t1.EmailConfirmCodeExpire,
	ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
	t1.EmailConfirmLastSentAt,
	t1.ResetPasswordToken,
	t1.ResetPasswordTokenExpire,
    t1.RememberMeToken,
	t1.RememberMeExpire,
	t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE Email = @Email
    AND IsActive = 1
END

GO

-- dbo.sp_User_GetByGoogleId

IF OBJECT_ID('dbo.sp_User_GetByGoogleId', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_GetByGoogleId]
GO

-- ---------------------------------------------------------------------
-- Pasif kullanıcıyı da döndürür: controller "hesap pasif" mesajı verebilsin.
CREATE   PROCEDURE [dbo].[sp_User_GetByGoogleId]
    @GoogleId NVARCHAR(100)
AS
BEGIN
    SELECT t1.Id,FirstName,LastName,
	(t1.FirstName + ' ' + t1.LastName) AS FullName,
    (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
	Email,PasswordHash,PhoneNumber,BirthDate,IsActive,t1.RoleId, t2.Name RoleName,
    t1.IsEmailConfirmed,
	t1.EmailConfirmCode,
	t1.EmailConfirmCodeExpire,
	ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
	t1.EmailConfirmLastSentAt,
	t1.ResetPasswordToken,
	t1.ResetPasswordTokenExpire,
    t1.RememberMeToken, t1.RememberMeExpire,
	t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE t1.GoogleId = @GoogleId
END

GO

-- dbo.sp_User_GetById

IF OBJECT_ID('dbo.sp_User_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_GetById]
GO

-- ---------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[sp_User_GetById]
    @Id INT
AS
BEGIN
    SELECT t1.Id,FirstName,LastName,
	(t1.FirstName + ' ' + t1.LastName) AS FullName,
    (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
	Email,PasswordHash,PhoneNumber,BirthDate,IsActive,t1.RoleId, t2.Name RoleName,
    t1.IsEmailConfirmed,
	t1.EmailConfirmCode,
	t1.EmailConfirmCodeExpire,
	ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
	t1.EmailConfirmLastSentAt,
	t1.ResetPasswordToken,
	t1.ResetPasswordTokenExpire,
    t1.RememberMeToken, t1.RememberMeExpire,
	t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE t1.Id = @Id
END

GO

-- dbo.sp_User_GetByRememberMeToken

IF OBJECT_ID('dbo.sp_User_GetByRememberMeToken', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_GetByRememberMeToken]
GO

-- ---------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[sp_User_GetByRememberMeToken]
    @Token NVARCHAR(200)
AS
BEGIN
    SELECT t1.Id,FirstName,LastName,
	(t1.FirstName + ' ' + t1.LastName) AS FullName,
    (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
	Email,PasswordHash,PhoneNumber,BirthDate,IsActive,t1.RoleId, t2.Name RoleName,
    t1.IsEmailConfirmed,
	t1.EmailConfirmCode,
	t1.EmailConfirmCodeExpire,
	ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
	t1.EmailConfirmLastSentAt,
	t1.ResetPasswordToken,
	t1.ResetPasswordTokenExpire,
    t1.RememberMeToken, t1.RememberMeExpire,
	t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE RememberMeToken = @Token
    AND IsActive = 1
END

GO

-- dbo.sp_User_Insert

IF OBJECT_ID('dbo.sp_User_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_Insert]
GO

-- ---------------------------------------------------------------------
-- @PasswordHash Google kullanıcısında NULL gelir, @GoogleId opsiyonel.
CREATE   PROCEDURE [dbo].[sp_User_Insert]
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @Email NVARCHAR(100),
    @PasswordHash NVARCHAR(256) = NULL,
    @PhoneNumber NVARCHAR(20),
    @BirthDate DATE,
    @IsActive BIT,
    @RoleId	INT,
    @AcceptMembershipAgreement BIT,
    @AcceptKvkk BIT,
    @AgreementAcceptedIp NVARCHAR(100),
    @IsEmailConfirmed BIT,
    @EmailConfirmCode NVARCHAR(20),
    @EmailConfirmCodeExpire DATETIME,
	@EmailConfirmAttemptCount INT,
	@EmailConfirmLastSentAt DATETIME,
	@GoogleId NVARCHAR(100) = NULL
AS
BEGIN
    INSERT INTO [User]
    (FirstName, LastName, Email, PasswordHash, PhoneNumber, BirthDate,IsActive,
    RoleId ,AcceptMembershipAgreement,AcceptKvkk,AgreementAcceptedAt,AgreementAcceptedIp,
    IsEmailConfirmed,EmailConfirmCode,EmailConfirmCodeExpire,EmailConfirmAttemptCount,EmailConfirmLastSentAt,
    GoogleId)
    VALUES
    (@FirstName, @LastName, @Email, @PasswordHash, @PhoneNumber, @BirthDate,@IsActive,
    @RoleId,@AcceptMembershipAgreement,@AcceptKvkk,getdate(),@AgreementAcceptedIp,
    @IsEmailConfirmed,@EmailConfirmCode,@EmailConfirmCodeExpire,@EmailConfirmAttemptCount,@EmailConfirmLastSentAt,
    @GoogleId)
END

GO

-- dbo.sp_User_IsEmailExists

IF OBJECT_ID('dbo.sp_User_IsEmailExists', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_IsEmailExists]
GO
CREATE PROCEDURE [dbo].[sp_User_IsEmailExists]
    @Email NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM [User]
        WHERE Email = @Email
        AND IsActive = 1
    )
        SELECT 1;
    ELSE
        SELECT 0;
END











































GO

-- dbo.sp_User_LinkGoogle

IF OBJECT_ID('dbo.sp_User_LinkGoogle', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_LinkGoogle]
GO

-- ---------------------------------------------------------------------
-- Mevcut (e-posta ile kayıtlı) hesabı Google hesabına bağlar.
-- Google e-postayı doğrulanmış gönderdiği için e-posta doğrulandı sayılır.
CREATE   PROCEDURE [dbo].[sp_User_LinkGoogle]
    @UserId INT,
    @GoogleId NVARCHAR(100)
AS
BEGIN
    UPDATE [User]
    SET GoogleId = @GoogleId,
        IsEmailConfirmed = 1,
        EmailConfirmCode = NULL,
        EmailConfirmCodeExpire = NULL
    WHERE Id = @UserId
END

GO

-- dbo.sp_User_List

IF OBJECT_ID('dbo.sp_User_List', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_List]
GO

-- ---------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[sp_User_List]
AS
BEGIN
    SELECT
        t1.Id,
        FirstName,
        LastName,
		(t1.FirstName + ' ' + t1.LastName) AS FullName,
        (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
        Email,
        PhoneNumber,
        BirthDate,
        IsActive,t1.RoleId, t2.Name RoleName,
        t1.IsEmailConfirmed,
		t1.EmailConfirmCode,
		t1.EmailConfirmCodeExpire,
		ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
		t1.EmailConfirmLastSentAt,
		t1.ResetPasswordToken,
		t1.ResetPasswordTokenExpire,
        t1.RememberMeToken, t1.RememberMeExpire,
		t1.PasswordHash,
		t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    ORDER BY t1.Id DESC
END

GO

-- dbo.sp_User_ResendConfirmationEmail

IF OBJECT_ID('dbo.sp_User_ResendConfirmationEmail', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_ResendConfirmationEmail]
GO
CREATE PROCEDURE [dbo].[sp_User_ResendConfirmationEmail]
    @Email NVARCHAR(100),
    @EmailConfirmCode NVARCHAR(20),
    @EmailConfirmCodeExpire DATETIME,
	@EmailConfirmAttemptCount INT,
	@EmailConfirmLastSentAt DATETIME
AS
BEGIN
	UPDATE [User]
	SET 
	EmailConfirmCode = @EmailConfirmCode,
	EmailConfirmCodeExpire = @EmailConfirmCodeExpire,
	EmailConfirmAttemptCount =@EmailConfirmAttemptCount,
	EmailConfirmLastSentAt = @EmailConfirmLastSentAt
	WHERE
	Email = @Email
END





















GO

-- dbo.sp_User_ResetPassword

IF OBJECT_ID('dbo.sp_User_ResetPassword', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_ResetPassword]
GO

CREATE PROCEDURE [dbo].[sp_User_ResetPassword]
    @UserId INT,
    @PasswordHash NVARCHAR(MAX)
AS
BEGIN
    UPDATE [User]
    SET PasswordHash = @PasswordHash,
        ResetPasswordToken = NULL,
        ResetPasswordTokenExpire = NULL
    WHERE Id = @UserId
END










































GO

-- dbo.sp_User_SetRememberMeToken

IF OBJECT_ID('dbo.sp_User_SetRememberMeToken', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_SetRememberMeToken]
GO
CREATE PROCEDURE [dbo].[sp_User_SetRememberMeToken]
    @UserId INT,
    @Token NVARCHAR(200),
    @Expire DATETIME
AS
BEGIN
    UPDATE [User]
    SET RememberMeToken = @Token,
        RememberMeExpire = @Expire
    WHERE Id = @UserId
END











































GO

-- dbo.sp_User_SetResetPasswordToken

IF OBJECT_ID('dbo.sp_User_SetResetPasswordToken', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_SetResetPasswordToken]
GO
CREATE PROCEDURE [dbo].[sp_User_SetResetPasswordToken]
    @UserId INT,
    @Token NVARCHAR(200),
    @Expire DATETIME
AS
BEGIN
    UPDATE [User]
    SET ResetPasswordToken = @Token,
        ResetPasswordTokenExpire = @Expire
    WHERE Id = @UserId
END











































GO

-- dbo.sp_User_Update

IF OBJECT_ID('dbo.sp_User_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_User_Update]
GO
CREATE PROCEDURE [dbo].[sp_User_Update]
    @Id INT,
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @PhoneNumber NVARCHAR(20),
    @BirthDate DATE,
	@Email NVARCHAR(100)

AS
BEGIN
-- Emaili başka bir kullanıcı kullanıyor mu?
    IF EXISTS (
        SELECT 1
        FROM [User]
        WHERE Email = @Email
        AND IsActive = 1
		AND  Id <> @Id
    )
	BEGIN
        SELECT 0 AS Result, '{0} kullanılıyor. Başka bir email adresi deneyiniz.' AS [Message]
		RETURN
	END


	DECLARE @CurrentEmail NVARCHAR(100)
	SELECT @CurrentEmail =Email FROM [User] WHERE  Id = @Id

	DECLARE @IsCurrenEmailConfirmed BIT
	SELECT @IsCurrenEmailConfirmed =IsEmailConfirmed FROM [User] WHERE  Id = @Id

    IF(@CurrentEmail<>@Email)
	BEGIN
	    IF(@IsCurrenEmailConfirmed = 1)
		BEGIN
			UPDATE [User]
			SET
				FirstName = @FirstName,
				LastName = @LastName,
				PhoneNumber = @PhoneNumber,
				BirthDate = @BirthDate,
				Email = @Email,
				IsEmailConfirmed = 0,
				EmailConfirmCode = NULL,
				EmailConfirmCodeExpire = NULL,
				EmailConfirmAttemptCount =0,
				EmailConfirmLastSentAt = NULL
			WHERE Id = @Id
			SELECT 2 AS Result, 'Güncellendi. Yeni email adresini doğrulayınız.' AS [Message]
		END
		ELSE
		BEGIN
			UPDATE [User]
			SET
				FirstName = @FirstName,
				LastName = @LastName,
				PhoneNumber = @PhoneNumber,
				BirthDate = @BirthDate,
				Email = @Email
			WHERE Id = @Id
			SELECT 1 AS Result, 'Güncellendi.' AS [Message]
		END

	END
	ELSE
	BEGIN
		UPDATE [User]
		SET
			FirstName = @FirstName,
			LastName = @LastName,
			PhoneNumber = @PhoneNumber,
			BirthDate = @BirthDate
		WHERE Id = @Id
		SELECT 1 AS Result, 'Güncellendi' AS [Message]

	END



END

















































GO

-- dbo.sp_UserAddress_Delete

IF OBJECT_ID('dbo.sp_UserAddress_Delete', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UserAddress_Delete]
GO
CREATE PROCEDURE [dbo].[sp_UserAddress_Delete]
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM UserAddress
    WHERE Id = @Id;
END

















































GO

-- dbo.sp_UserAddress_GetById

IF OBJECT_ID('dbo.sp_UserAddress_GetById', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UserAddress_GetById]
GO
CREATE PROCEDURE [dbo].[sp_UserAddress_GetById]
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        Id,
        UserId,
        Ad,
        Soyad,
        Telefon,
        Il,
        Ilce,
        Mahalle,
        Adres,
        Baslik,
        IsDefault
    FROM UserAddress
    WHERE Id = @Id
    ORDER BY IsDefault DESC, Id DESC;
END

















































GO

-- dbo.sp_UserAddress_GetDefault

IF OBJECT_ID('dbo.sp_UserAddress_GetDefault', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UserAddress_GetDefault]
GO
CREATE PROCEDURE [dbo].[sp_UserAddress_GetDefault]
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1 *
    FROM UserAddress
    WHERE UserId = @UserId AND IsDefault = 1;
END

















































GO

-- dbo.sp_UserAddress_Insert

IF OBJECT_ID('dbo.sp_UserAddress_Insert', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UserAddress_Insert]
GO
CREATE PROCEDURE [dbo].[sp_UserAddress_Insert]
    @UserId INT,
    @Ad NVARCHAR(100),
    @Soyad NVARCHAR(100),
    @Telefon NVARCHAR(20),
    @Il NVARCHAR(50),
    @Ilce NVARCHAR(100),
    @Mahalle NVARCHAR(100),
    @Adres NVARCHAR(MAX),
    @Baslik NVARCHAR(20),
    @IsDefault BIT
AS
BEGIN
    SET NOCOUNT ON;

    -- Eğer yeni adres default ise, diğerlerini kapat
    IF (@IsDefault = 1)
    BEGIN
        UPDATE UserAddress
        SET IsDefault = 0
        WHERE UserId = @UserId;
    END

    INSERT INTO UserAddress
    (
        UserId, Ad, Soyad, Telefon,
        Il, Ilce, Mahalle, Adres,
        Baslik, IsDefault
    )
    VALUES
    (
        @UserId, @Ad, @Soyad, @Telefon,
        @Il, @Ilce, @Mahalle, @Adres,
        @Baslik, @IsDefault
    );
END

















































GO

-- dbo.sp_UserAddress_ListByUserId

IF OBJECT_ID('dbo.sp_UserAddress_ListByUserId', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UserAddress_ListByUserId]
GO
CREATE PROCEDURE [dbo].[sp_UserAddress_ListByUserId]
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        Id,
        UserId,
        Ad,
        Soyad,
        Telefon,
        Il,
        Ilce,
        Mahalle,
        Adres,
        Baslik,
        IsDefault
    FROM UserAddress
    WHERE UserId = @UserId
    ORDER BY IsDefault DESC, Id DESC;
END

















































GO

-- dbo.sp_UserAddress_Update

IF OBJECT_ID('dbo.sp_UserAddress_Update', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UserAddress_Update]
GO
CREATE PROCEDURE [dbo].[sp_UserAddress_Update]
    @Id INT,
    @UserId INT,
    @Ad NVARCHAR(100),
    @Soyad NVARCHAR(100),
    @Telefon NVARCHAR(20),
    @Il NVARCHAR(50),
    @Ilce NVARCHAR(100),
    @Mahalle NVARCHAR(100),
    @Adres NVARCHAR(MAX),
    @Baslik NVARCHAR(20),
    @IsDefault BIT
AS
BEGIN
    SET NOCOUNT ON;

    -- Eğer bu adres default olacaksa
    IF (@IsDefault = 1)
    BEGIN
        UPDATE UserAddress
        SET IsDefault = 0
        WHERE UserId = @UserId
          AND Id <> @Id;
    END

    UPDATE UserAddress
    SET
        Ad = @Ad,
        Soyad = @Soyad,
        Telefon = @Telefon,
        Il = @Il,
        Ilce = @Ilce,
        Mahalle = @Mahalle,
        Adres = @Adres,
        Baslik = @Baslik,
        IsDefault = @IsDefault
    WHERE Id = @Id;
END

















































GO

-- dbo.sp_UserGetByUserNameAndPassword

IF OBJECT_ID('dbo.sp_UserGetByUserNameAndPassword', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_UserGetByUserNameAndPassword]
GO
CREATE PROCEDURE [dbo].[sp_UserGetByUserNameAndPassword]
    @UserName NVARCHAR(50),
    @Password NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        Id,
        UserName,
        Email,
        Name,
        RoleId
    FROM [UserTable]
    WHERE UserName = @UserName 
      AND Password = @Password;
END































GO


-- ===============================
-- VIEWS
-- ===============================
-- dbo.vReturnDetail

IF OBJECT_ID('dbo.vReturnDetail', 'V') IS NOT NULL
    DROP VIEW [dbo].[vReturnDetail]
GO

CREATE VIEW [dbo].[vReturnDetail]
AS
select 
t1.Id,t1.ReturnId,t1.OrderDetailId,t1.ProductId,t1.ReturnUnitPrice,t1.ReturnQuantity,t1.ReturnLineTotal,
t5.LastStatus,t5.LastIslemTarihi,t5.LastUserid
from ReturnDetail t1 
LEFT OUTER JOIN vReturnHeader t5 on t1.ReturnId = t5.Id


















GO

-- dbo.vReturnHeader

IF OBJECT_ID('dbo.vReturnHeader', 'V') IS NOT NULL
    DROP VIEW [dbo].[vReturnHeader]
GO
CREATE       VIEW [dbo].[vReturnHeader]
AS
SELECT 
t1.Id,t1.UserId,t1.ReturnRequestDate,t1.OrderId,t1.ReasonId,t1.ReasonDesc,
s.StatusForReturnCode AS LastStatus,
s.Aciklama AS LastStatusDesc,
s.IslemTarihi AS LastIslemTarihi,
s.IslemUserid AS LastUserid,
BankName,
IBAN,
AccountHolderName,
ReturnCargoAmount,
IsFinalReturnForOrder
FROM ReturnHeader t1
OUTER APPLY
(
SELECT TOP 1 ts.StatusForReturnCode,tsta.Aciklama,ts.IslemTarihi,ts.IslemUserid 
FROM ReturnHeaderStatus ts
LEFT JOIN StatusForReturn tsta ON ts.StatusForReturnCode = tsta.Code
WHERE ts.Iptal = 0 AND ts.ReturnHeaderId=t1.Id
ORDER BY ts.IslemTarihi DESC
) s




















GO

