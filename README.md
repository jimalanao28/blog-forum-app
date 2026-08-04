# Blog Forum App

A simple Blog/Forum application built with **Flutter** and **Supabase**, developed as a technical assessment project.

**Live demo:** https://jimalanao28.github.io/blog-forum-app/
**Repository:** https://github.com/jimalanao28/blog-forum-app

## Tech Stack

- **Flutter** (Web) — UI framework
- **Provider** — state management
- **go_router** — routing/navigation
- **Supabase** — backend (Authentication, PostgreSQL database, Storage for images)

## Features

### Authentication
- Register (email & password)
- Login
- Logout

### Posts
- Public post listing with multi-image previews and pagination (visible whether logged in or out)
- Create post with multiple image uploads
- View post detail with full-size images
- Edit post — update title/content, add or remove images
- Delete post

### Comments
- Add comments on any post, with optional multiple image uploads
- Edit own comments
- Delete own comments

### Profile
- Update display name
- Upload / change / remove profile photo

## Project Structure

```
lib/
  main.dart              # App entry point, routing, provider setup
  models/                 # Post, Comment, Profile data models
  providers/               # State management (Auth, Post, Comment)
  services/                # Supabase queries (auth, posts, comments, storage, profile)
  screens/
    auth/                  # Login / Register
    posts/                 # List, detail, create/edit form
    profile/                # Profile page
  widgets/                 # Shared UI components
```

## Running Locally

1. Clone the repo:
   ```bash
   git clone https://github.com/jimalanao28/blog-forum-app.git
   cd blog-forum-app
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Create your own [Supabase](https://supabase.com) project, then in `lib/main.dart` update the `Supabase.initialize()` call with your own project URL and publishable (anon) key.
4. Run the SQL setup (table creation, RLS policies, storage buckets) — see `supabase_schema.sql` in this repo (or the setup notes below) to replicate the database structure.
5. Run the app:
   ```bash
   flutter run -d chrome
   ```

## Deployment

The live version is built for web and deployed via GitHub Pages from the `gh-pages` branch:
```bash
flutter build web --release --base-href /blog-forum-app/
```

## Notes

This project was built end-to-end (Flutter setup, Supabase schema/RLS design, Provider architecture, go_router migration, multi-image upload/delete for posts and comments, and deployment) in approximately **8 hours of active development time**.
