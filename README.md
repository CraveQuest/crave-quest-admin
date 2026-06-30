# Crave Quest Admin 🛠️

Admin control panel for **Crave Quest** — a real, operating homemade food business based in Rawalpindi/Islamabad, Pakistan.

## 📱 About

Crave Quest Admin is the business management companion to the Crave Quest customer app. It allows the business owner to manage orders, control store availability, and track business performance — all in real time via Firebase.

## ✨ Features (Phase 1)

- 🔐 Secure admin-only authentication
- 📋 Real-time order management with status tracking
- 💳 Payment confirmation workflow (Payment Pending → Pending → Preparing → Delivered)
- 🏪 Store open/close control with live customer app sync
- 📊 Business analytics dashboard (daily/monthly orders, revenue, growth %, best sellers, 7-day trends)
- 📈 Real-time dashboard with live order counts

## 🛠️ Tech Stack

- **Framework:** Flutter (Dart)
- **Backend:** Firebase (Firestore, Authentication)
- **State Management:** StreamBuilder (real-time data sync)
- **Architecture:** Two-app system sharing a single Firebase backend

## 🏗️ Architecture
Customer App (Flutter) ──┐
├──► Firebase (Firestore + Auth)
Admin App (Flutter)   ────┘
Both apps read and write to the same Firestore database, enabling real-time order flow from customer to admin.

## 🚀 Future Roadmap

- Live chat between admin and customers
- Menu management (add/edit/delete items)
- Business profile and delivery settings (remote config)
- Push notifications for new orders
- Multi-admin support with role-based access

## 📸 Screenshots

<img width="788" height="1600" alt="WhatsApp Image 2026-07-01 at 12 04 07 AM" src="https://github.com/user-attachments/assets/67b5ede9-2c5e-4925-bfa4-b698cb7c7039" />
<img width="788" height="1600" alt="WhatsApp Image 2026-07-01 at 12 04 07 AM" src="https://github.com/user-attachments/assets/09d5045c-74e0-4647-863e-cb97788e11b8" />
<img width="843" height="1600" alt="image" src="https://github.com/user-attachments/assets/94f83f82-e289-4cc0-89e6-c3866e857038" />
<img width="1080" height="1128" alt="image" src="https://github.com/user-attachments/assets/e63227c8-9820-40d4-92f8-c4b1fbf95560" />
<img width="788" height="1600" alt="image" src="https://github.com/user-attachments/assets/7edf3112-af91-4bc8-b8e5-59bb3a5e578a" />
<img width="758" height="1600" alt="image" src="https://github.com/user-attachments/assets/aed207c3-61c6-4c18-9125-86ddd10eb12a" />
<img width="759" height="1600" alt="image" src="https://github.com/user-attachments/assets/7942f5ca-e627-4c23-a8e4-86537a199549" />
<img width="759" height="1600" alt="image" src="https://github.com/user-attachments/assets/f4ac01e2-ff79-423b-9eb3-f4d4e56f615e" />
<img width="761" height="1600" alt="image" src="https://github.com/user-attachments/assets/70b624e2-b668-4234-ace8-f828a2a6ae3c" />
<img width="760" height="1600" alt="image" src="https://github.com/user-attachments/assets/9bdfb4ea-f715-4f04-98b4-f783429935a1" />
<img width="809" height="1600" alt="image" src="https://github.com/user-attachments/assets/9fa5ebde-d3b8-431f-990b-1c724789e0dc" />
<img width="912" height="1600" alt="image" src="https://github.com/user-attachments/assets/377ffc7c-8ef1-46c0-8fd4-831936626b03" />
<img width="1080" height="1482" alt="image" src="https://github.com/user-attachments/assets/7bd4b717-fea8-4cf0-8c7c-fd0748deb52e" />
<img width="1080" height="971" alt="image" src="https://github.com/user-attachments/assets/42537097-a8ce-47e8-abc0-7e12ced2bf3c" />
<img width="1080" height="971" alt="image" src="https://github.com/user-attachments/assets/79ebf2ac-605a-43aa-8492-8bbd116d24d2" />


## 👩‍💻 About the Business

Crave Quest is a real homemade food business, founded and run by a Computer Science student, serving fresh, made-to-order savory and baked items in Rawalpindi/Islamabad.
