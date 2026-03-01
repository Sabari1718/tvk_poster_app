# Testing TVK Poster APIs in Postman

## 1. Base URL

Use this for all requests:

```
https://tvkposter.in/api
```

---

## 2. Headers (add in Postman → Headers tab)

| Key             | Value                        | When to use                    |
|-----------------|------------------------------|--------------------------------|
| poster_check    | HTRF35Poster90io@#Xcv100RF   | **Every request**              |
| Content-Type    | application/json             | POST with JSON body            |
| Content-Type    | multipart/form-data          | POST with file upload          |
| locale          | en                           | Most APIs (or use `ta` for Tamil) |
| Authorization   | Bearer HTRF35Poster90io@#Xcv100RF | APIs that need auth (or use token from login/register) |

**Minimal set for most APIs:**  
`poster_check`, `Content-Type`, `locale`, and `Authorization` (for authenticated endpoints).

---

## 3. No-auth APIs (good to test first)

### Basic details (GET)

- **Method:** GET  
- **URL:** `https://tvkposter.in/api/p1-basic-details`  
- **Headers:**  
  - `poster_check` = `HTRF35Poster90io@#Xcv100RF`  
  - `locale` = `en`  
- **Body:** none  

---

### Login (POST) – if your backend supports it

- **Method:** POST  
- **URL:** `https://tvkposter.in/api/p1-user-login`  
- **Headers:**  
  - `poster_check` = `HTRF35Poster90io@#Xcv100RF`  
  - `Content-Type` = `application/json`  
- **Body (raw → JSON):**

```json
{
  "p1_mobile": "9876543210",
  "p1_password": "your_password"
}
```

*(Replace with your backend’s actual field names if different, e.g. `mobile`, `password`.)*

Use the token from the response in `Authorization` for other APIs.

---

### Register (POST)

- **Method:** POST  
- **URL:** `https://tvkposter.in/api/p1-user-register`  
- **Headers:**  
  - `poster_check` = `HTRF35Poster90io@#Xcv100RF`  
  - `Content-Type` = `application/json`  
- **Body (raw → JSON):**

```json
{
  "p1_full_name": "Test User",
  "p1_country_code": "+91",
  "p1_mobile": "9876543210",
  "p1_email": "test@example.com",
  "p1_password": "password123",
  "p1_registerd_at": "2024-01-01 00:00:00",
  "p1_mla_place": "1",
  "p1_user_token": "device_token_here"
}
```

---

## 4. Auth APIs (need Authorization header)

After login/register, copy the token (e.g. `Bearer xyz...`) and add:

**Header:** `Authorization` = `Bearer <your_token>`

Then test for example:

### Dashboard

- **Method:** POST  
- **URL:** `https://tvkposter.in/api/p1-dashboard`  
- **Headers:**  
  - `poster_check` = `HTRF35Poster90io@#Xcv100RF`  
  - `Content-Type` = `application/json`  
  - `Authorization` = `Bearer <your_token>`  
  - `locale` = `en`  
- **Body (raw → JSON):**

```json
{
  "locale": "en"
}
```

### Profile info

- **Method:** POST  
- **URL:** `https://tvkposter.in/api/p1-profile-info`  
- **Headers:** same as Dashboard  
- **Body (raw → JSON):**

```json
{
  "locale": "en"
}
```

### Forget password (no auth in app)

- **Method:** POST  
- **URL:** `https://tvkposter.in/api/p1-update-password`  
- **Headers:**  
  - `poster_check` = `HTRF35Poster90io@#Xcv100RF`  
  - `Content-Type` = `application/json`  
- **Body (raw → JSON):**

```json
{
  "p1_mobile": "9876543210",
  "p1_new_password": "newpass123",
  "p1_confirm_password": "newpass123"
}
```

---

## 5. APIs with file upload (form-data)

In Postman:

1. Select **Body** → **form-data**.
2. Add the fields below. For file fields, change type to **File** and choose a file.

### Edit profile (update info)

- **Method:** POST  
- **URL:** `https://tvkposter.in/api/p1-update-info`  
- **Headers:**  
  - `poster_check` = `HTRF35Poster90io@#Xcv100RF`  
  - `Authorization` = `Bearer <your_token>`  
  - `locale` = `en`  
  - Leave **Content-Type** to Postman (it sets multipart for form-data).  
- **Body → form-data:**

| Key           | Type  | Value        |
|---------------|-------|--------------|
| p1_full_name  | Text  | Your Name    |
| p1_mobile     | Text  | 9876543210   |
| p1_photo      | File  | (select image) |

### Remove background

- **Method:** POST  
- **URL:** `https://tvkposter.in/api/remove-bg`  
- **Headers:**  
  - `poster_check` = `HTRF35Poster90io@#Xcv100RF`  
  - `Authorization` = `Bearer <your_token>`  
  - `locale` = `en`  
- **Body → form-data:**

| Key   | Type | Value      |
|-------|------|------------|
| photo | File | (select image) |

---

## 6. Quick checklist in Postman

1. **URL:** `https://tvkposter.in/api` + endpoint (e.g. `/p1-dashboard`).  
2. **Method:** GET or POST as per API.  
3. **Headers:**  
   - `poster_check` = `HTRF35Poster90io@#Xcv100RF`  
   - `Content-Type` = `application/json` (for JSON) or use form-data.  
   - `locale` = `en` (or `ta`).  
   - `Authorization` = `Bearer <token>` for protected APIs.  
4. **Body:**  
   - JSON: **Body → raw → JSON**, then type the JSON.  
   - File upload: **Body → form-data**, add keys and choose File where needed.

---

## 7. Suggested order to test

1. **GET** `https://tvkposter.in/api/p1-basic-details` (only headers, no body).  
2. **POST** `https://tvkposter.in/api/p1-user-login` or **p1-user-register** (get token).  
3. **POST** `https://tvkposter.in/api/p1-dashboard` with `Authorization` + body `{"locale":"en"}`.

If step 1 works, base URL and `poster_check` are correct. If 2 works, you can use the token for all other auth APIs as shown above.
