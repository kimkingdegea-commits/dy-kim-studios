# DY KIM STUDIOS — Owner Control Room Blueprint

## Goal

A private control room for the studio owner to manage the public website without editing HTML manually.

## Dashboard areas

### 1. Overview
- Total published resources
- Pending contributor submissions
- Recent comments and reports
- Featured video currently displayed
- Recent announcements

### 2. Resource library
- Upload a file with title, description, category and version
- Publish, unpublish, replace or delete a resource
- Preview the public download page
- Record file type and size
- Show a clear free-download label

### 3. Featured videos
- Add a YouTube video URL
- Set title, channel, description and thumbnail
- Choose which video appears first
- Remove outdated features

### 4. Announcements
- Draft, schedule and publish studio updates
- Pin an important announcement
- Archive old announcements

### 5. Community moderation
- Review contributor applications
- Approve or reject submissions
- Hide or remove comments that violate published rules
- Review reports and maintain an action log

### 6. Settings and security
- Owner sign-in with a trusted authentication provider
- Role-based permissions for approved contributors
- Server-side authorization on every write operation
- File type and size validation
- Upload scanning and abuse controls
- Audit log for publishing, edits and moderation
- Account recovery and session expiry

## Recommended free-first architecture

- Public website: GitHub Pages (already in use).
- Source control: this GitHub repository.
- Authentication and database: a backend service with a free tier, selected only after checking its current limits and terms.
- File storage: a storage provider with a free tier for small assets; large MP4 files should use a dedicated video host.
- Never put private API keys, service-role keys or admin passwords in browser JavaScript or a public GitHub repository.

## Why the dashboard is not being published as a working admin page yet

GitHub Pages serves static public files. It cannot verify an owner password securely, keep private secrets, store user accounts, or authorize uploads and moderation. A password check written in JavaScript would be visible to every visitor and is not real security.

## Release stages

1. Choose and configure secure authentication and database.
2. Create the owner account and role permissions.
3. Build and test the private dashboard.
4. Connect resource metadata and storage.
5. Add contributor submissions and moderation.
6. Add comments, ratings and reporting.
7. Test authorization as owner, contributor and anonymous visitor before launch.

## Current website status

The public static site and three Markdown downloads are published in the GitHub repository. The features in this blueprint are planned, not yet operational.
