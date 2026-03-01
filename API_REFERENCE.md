# TVK Poster – API reference

**Base URL:** `https://tvkposter.in/api`

**Common headers (where applicable):**
- `poster_check`: `HTRF35Poster90io@#Xcv100RF`
- `Content-Type`: `application/json` or `multipart/form-data` as noted
- `Authorization`: `Bearer <token>` (for authenticated APIs)
- `locale`: `en` or `ta`

---

## 1. Login

**URL:** `https://tvkposter.in/api/p1-user-login`  
**Method:** `POST`  
**Note:** App currently uses token bypass; server login typically expects:

| Field     | Type   | Description |
|----------|--------|-------------|
| (mobile) | string | User mobile  |
| (password) | string | Password  |

---

## 2. Register

**URL:** `https://tvkposter.in/api/p1-user-register`  
**Method:** `POST`  
**Body (JSON):**

| Field           | Name in API       | Type   |
|----------------|-------------------|--------|
| Full name      | `p1_full_name`    | string |
| Country code   | `p1_country_code` | string |
| Mobile         | `p1_mobile`       | string |
| Email          | `p1_email`       | string |
| Password       | `p1_password`    | string |
| Registered at  | `p1_registerd_at`| string |
| Category ID    | `p1_mla_place`   | string |
| Device token   | `p1_user_token`  | string |

---

## 3. Basic details

**URL:** `https://tvkposter.in/api/p1-basic-details`  
**Method:** `GET`  
**Headers:** `poster_check`, `locale`  
**Body:** None

---

## 4. Dashboard (home)

**URL:** `https://tvkposter.in/api/p1-dashboard`  
**Method:** `POST`  
**Body (JSON):**

| Field   | Name     | Type   |
|--------|----------|--------|
| Locale | `locale` | string |

---

## 5. Profile / account info

**URL:** `https://tvkposter.in/api/p1-profile-info`  
**Method:** `POST`  
**Body (JSON):**

| Field   | Name     | Type   |
|--------|----------|--------|
| Locale | `locale` | string |

---

## 6. Subscriptions

**URL:** `https://tvkposter.in/api/p1-subscriptions`  
**Method:** `POST`  
**Body (JSON):**

| Field   | Name     | Type   |
|--------|----------|--------|
| Locale | `locale` | string |

---

## 7. My frame (get)

**URL:** `https://tvkposter.in/api/p1-get-my-frame`  
**Method:** `POST`  
**Body (JSON):**

| Field   | Name     | Type   |
|--------|----------|--------|
| Locale | `locale` | string |

---

## 8. Frame upload (update)

**URL:** `https://tvkposter.in/api/p1-frame-update`  
**Method:** `POST`  
**Content-Type:** `multipart/form-data`  
**Body (form):**

| Field      | Name          | Type   |
|-----------|----------------|--------|
| Full name | `p1_full_name` | string |
| Title 1   | `p1_title1`    | string |
| Title 2   | `p1_title2`   | string |
| Title 3   | `p1_title3`   | string |
| (optional) Frames | `p1_frams[]` | file[] |

---

## 9. Offline payment info

**URL:** `https://tvkposter.in/api/p1-payment-offline`  
**Method:** `GET`  
**Body:** None

---

## 10. Create order

**URL:** `https://tvkposter.in/api/p1-order-create`  
**Method:** `POST`  
**Body (JSON):**

| Field            | Name                 | Type   |
|-----------------|----------------------|--------|
| Subscription ID | `p1_subscription_id` | string |

---

## 11. Edit profile (update info)

**URL:** `https://tvkposter.in/api/p1-update-info`  
**Method:** `POST`  
**Content-Type:** `multipart/form-data`  
**Body (form):**

| Field       | Name           | Type   |
|------------|-----------------|--------|
| Full name  | `p1_full_name`  | string |
| Mobile     | `p1_mobile`     | string |
| Photo      | `p1_photo`     | file (optional) |

---

## 12. Payment details

**URL:** `https://tvkposter.in/api/p1-payment-info`  
**Method:** `GET`  
**Body:** None

---

## 13. Category posters

**URL:** `https://tvkposter.in/api/p1-category-poster?page={pageNum}`  
**Method:** `POST`  
**Body (form):**

| Field        | Name             | Type   |
|-------------|------------------|--------|
| Locale      | `locale`         | string |
| Category ID | `p1_category_id` | string |

**Query:** `page` = page number

---

## 14. Delete account

**URL:** `https://tvkposter.in/api/p1-user-delete-account`  
**Method:** `POST`  
**Body:** None (auth via header)

---

## 15. Forget password (update password)

**URL:** `https://tvkposter.in/api/p1-update-password`  
**Method:** `POST`  
**Body (JSON):**

| Field           | Name                  | Type   |
|----------------|------------------------|--------|
| Mobile         | `p1_mobile`            | string |
| New password   | `p1_new_password`      | string |
| Confirm password | `p1_confirm_password` | string |

---

## 16. Confirm offline payment (upload receipt)

**URL:** `https://tvkposter.in/api/p1-confirm-offline`  
**Method:** `POST`  
**Content-Type:** `multipart/form-data`  
**Body (form):**

| Field          | Name              | Type   |
|---------------|-------------------|--------|
| Receipt image | `payment_photo`   | file   |
| Subscription ID | `subscription_id` | string |
| Payment type  | `payment_type`    | string (e.g. `offline`) |

---

## 17. PayU create order

**URL:** `https://tvkposter.in/api/p1-payu-create-order`  
**Method:** `POST`  
**Note:** App also uses `https://lotusposter.in/api/p1-payu-create-order` in code.  
**Body (JSON):**

| Field            | Name                 | Type   |
|-----------------|----------------------|--------|
| Subscription ID | `p1_subscription_id` | string |
| Amount          | `p1_amount`          | string |
| Locale          | `locale`             | string |

---

## 18. Today poster

**URL:** `https://tvkposter.in/api/p1-today-poster`  
**Method:** `POST`  
**Body (JSON):**

| Field   | Name     | Type   |
|--------|----------|--------|
| Locale | `locale` | string |

---

## 19. Get feed / business feed

**URL:** `https://tvkposter.in/api/p1-get-feed`  
**Method:** `POST`  
**Body (JSON):**

| Field   | Name     | Type   |
|--------|----------|--------|
| Locale | `locale` | string |

---

## 20. My poster (trends)

**URL:** `https://tvkposter.in/api/p1-my-poster?page={pageNum}`  
**Method:** `POST`  
**Body:** None (auth + locale in headers)  
**Query:** `page` = page number

---

## 21. Remove background

**URL:** `https://tvkposter.in/api/remove-bg`  
**Method:** `POST`  
**Content-Type:** `multipart/form-data`  
**Body (form):**

| Field  | Name   | Type |
|--------|--------|------|
| Photo  | `photo`| file |

---

## Summary table

| # | Endpoint              | Method | Main body/query fields |
|---|------------------------|--------|-------------------------|
| 1 | p1-user-login          | POST   | (mobile, password)      |
| 2 | p1-user-register       | POST   | p1_full_name, p1_country_code, p1_mobile, p1_email, p1_password, p1_registerd_at, p1_mla_place, p1_user_token |
| 3 | p1-basic-details       | GET    | — (header: locale)      |
| 4 | p1-dashboard           | POST   | locale                  |
| 5 | p1-profile-info        | POST   | locale                  |
| 6 | p1-subscriptions       | POST   | locale                  |
| 7 | p1-get-my-frame        | POST   | locale                  |
| 8 | p1-frame-update        | POST   | p1_full_name, p1_title1, p1_title2, p1_title3, [p1_frams[]] |
| 9 | p1-payment-offline     | GET    | —                       |
| 10 | p1-order-create        | POST   | p1_subscription_id      |
| 11 | p1-update-info         | POST   | p1_full_name, p1_mobile, [p1_photo] |
| 12 | p1-payment-info        | GET    | —                       |
| 13 | p1-category-poster      | POST   | locale, p1_category_id; query: page |
| 14 | p1-user-delete-account | POST   | —                       |
| 15 | p1-update-password     | POST   | p1_mobile, p1_new_password, p1_confirm_password |
| 16 | p1-confirm-offline     | POST   | payment_photo, subscription_id, payment_type |
| 17 | p1-payu-create-order   | POST   | p1_subscription_id, p1_amount, locale |
| 18 | p1-today-poster        | POST   | locale                  |
| 19 | p1-get-feed            | POST   | locale                  |
| 20 | p1-my-poster           | POST   | — (query: page)         |
| 21 | remove-bg               | POST   | photo (file)            |
