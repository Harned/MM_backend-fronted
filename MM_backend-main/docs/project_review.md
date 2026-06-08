# Обзор проекта «Малый Матфак» (MM)

> 📅 Дата ревью: 13.02.2026  
> 🔍 Анализ проведён на ветках `develop` обоих репозиториев

---

## Общая картина

|               | Бэкенд (`MM_backend`)                                                           | Фронтенд (`MM_web_page`)             |
| ------------- | ------------------------------------------------------------------------------- | ------------------------------------ |
| **Стек**      | Python 3.13, Flask 3.0, SQLAlchemy 2.0, PostgreSQL                              | React 19, Vite 7, TypeScript 5.9     |
| **Ветки**     | `main` (устаревшая), **`develop`** (активная), `feat/courses`, `feat/user_info` | `main`, **`develop`**, `web-front`   |
| **Коммитов**  | 30 (на develop)                                                                 | 8 (на develop)                       |
| **Состояние** | Ранняя стадия, есть модели и базовые CRUD                                       | **Заглушка** — только "В разработке" |

---

## Бэкенд: Архитектура

```mermaid
graph TD
    subgraph "Flask App"
        A["create_app()"] --> B["extensions.py"]
        A --> C["config.py"]
        B --> B1["db (SQLAlchemy)"]
        B --> B2["migrate (Alembic)"]
        B --> B3["jwt (JWTManager)"]
        B --> B4["cors (CORS)"]
    end

    subgraph "Blueprints (routes)"
        R1["/users"]
        R2["/parent"]
        R3["/child"]
        R4["/course"]
        R5["/auth — закомментирован"]
    end

    A --> R1
    A --> R2
    A --> R3
    A --> R4
```

### API-эндпоинты (4 blueprint'а)

| Blueprint | Метод | URL                      | Описание                  |
| --------- | ----- | ------------------------ | ------------------------- |
| `users`   | GET   | `/users/`                | Список всех пользователей |
| `users`   | GET   | `/users/user/<username>` | Пользователь по username  |
| `users`   | POST  | `/users/`                | Создание пользователя     |
| `parent`  | GET   | `/parent/<parent_id>`    | Расписание родителя       |
| `child`   | GET   | `/child/all`             | Все ученики с информацией |
| `course`  | GET   | `/course/`               | Список курсов             |
| `course`  | GET   | `/course/<course_id>`    | Курс по ID                |

### Модели базы данных (14 сущностей)

```mermaid
erDiagram
    user_info {
        UUID id PK
        UUID application_id
        String name
        String surname
        String patronymic
        String username UK
        String password
        String phone
        String email UK
        Text address
        Boolean temp_password
        Boolean is_active
    }

    parent {
        UUID id PK
        UUID user_id FK
    }

    child {
        UUID id PK
        UUID parent_id FK
        UUID user_id FK
        String school_name
        Integer class_number
        DateTime birth_day
    }

    teacher {
        UUID id PK
        UUID user_id FK
        Integer work_experience
        String work_place
        Enum teacher_type
    }

    course {
        UUID id PK
        String name_course
        Integer min_class
        Integer max_class
        Integer max_students
        Text description
    }

    group_table {
        UUID id PK
        UUID course_id FK
        Enum group_type
        DateTime year
        String day_of_week
        String time_set
        DateTime closure_date
    }

    lesson {
        UUID id PK
        UUID group_id FK
        UUID study_room_id FK
        DateTime lesson_date
        String lesson_topic
        Text homework
        Text materials_url
        Text comment
    }

    attendance {
        UUID id PK
        UUID lesson_id FK
        UUID child_id FK
        Boolean is_present
        Text comment
    }

    study_room {
        UUID id PK
        Integer number_room
        Boolean is_multimedia
        Integer max_students
        Integer count_PC
        String address
    }

    application {
        UUID id PK
        UUID user_id FK
        DateTime application_date
        Enum status
    }

    course_teacher {
        UUID id PK
        UUID course_id FK
        UUID teacher_id FK
    }

    group_child {
        UUID id PK
        UUID group_id FK
        UUID child_id FK
        DateTime application_date
    }

    child_knowledge {
        UUID id PK
        UUID child_id FK
        UUID course_id FK
        Text knowledge_level
    }

    user_info ||--o| parent : "user_id"
    user_info ||--o| child : "user_id"
    user_info ||--o| teacher : "user_id"
    parent ||--o{ child : "parent_id"
    child ||--o{ group_child : "child_id"
    group_table ||--o{ group_child : "group_id"
    course ||--o{ group_table : "course_id"
    group_table ||--o{ lesson : "group_id"
    lesson ||--o{ attendance : "lesson_id"
    study_room ||--o{ lesson : "study_room_id"
    teacher ||--o{ course_teacher : "teacher_id"
    course ||--o{ course_teacher : "course_id"
```

---

## 🐛 Обнаруженные баги и проблемы

### 🔴 Критические

| #   | Файл                                   | Проблема                                                                                                               |
| --- | -------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| 1   | `app/modules/users/models.py:20`       | **Пароль хранится в открытом виде**, максимум 16 символов. Комментарий в `service.py`: `# потом важно захешировать!!!` |
| 2   | `app/modules/group/models.py:23-26`    | `db.DataTime` — опечатка, должно быть `db.DateTime`. Также `db.column` (строчная 'c') вместо `db.Column`               |
| 3   | `app/modules/lesson/models.py:22`      | Та же ошибка: `db.DataTime` и `db.column`                                                                              |
| 4   | `app/modules/lesson/models.py:27`      | В `to_dict()` ссылается на `self.course_id`, но поле называется `group_id`                                             |
| 5   | `app/modules/group/models.py:30`       | В `to_dict()` ссылается на `self.min_class.value`, но поле называется `group_type`                                     |
| 6   | `app/modules/group_child/models.py:16` | `db.DataTime` — опечатка                                                                                               |
| 7   | `app/modules/study_room/models.py:18`  | `db.column` (строчная 'c')                                                                                             |
| 8   | `app/common/decorators.py:10`          | `auth_required` — заглушка, не проверяет JWT-токен                                                                     |

### 🟡 Архитектурные

| #   | Проблема                                                                                         |
| --- | ------------------------------------------------------------------------------------------------ |
| 9   | Сервисы используют **сырой SQL** (`text()`) вместо ORM-запросов — теряется весь смысл SQLAlchemy |
| 10  | **Нет foreign key** в моделях — поля `UUID` есть, но `db.ForeignKey()` нигде не указан           |
| 11  | **Нет relationship** между моделями — ORM-связи не настроены                                     |
| 12  | JWT и CORS инициализированы в `extensions.py`, но **нигде не используются** в `create_app()`     |
| 13  | **Нет миграций** — папка `migrations/` отсутствует                                               |
| 14  | Модуль `auth` закомментирован и не реализован                                                    |
| 15  | Файлы `common/exceptions.py` и `common/utils.py` — **пустые**                                    |
| 16  | Все поля в моделях `nullable=True` — нет обязательных полей                                      |

---

## Фронтенд: текущее состояние

**Полностью заглушка.** Единственный компонент `App.tsx`:

```tsx
function App() {
  return (
    <div className="background">
      <b style={{ fontSize: 44 }} className="text">
        Сайт малого матфака
      </b>
      <h3 className="text">В разработке</h3>
    </div>
  );
}
```

Фон — анимированный GIF (`back.gif`). Нет роутинга, компонентов, API-клиента.

---

## Структура файлов

### Бэкенд

```
MM_backend/ (ветка develop)
├── app/
│   ├── __init__.py          — create_app, регистрация blueprint'ов
│   ├── config.py            — Config из .env
│   ├── extensions.py        — db, migrate, jwt, cors
│   ├── common/
│   │   ├── decorators.py    — auth_required (заглушка)
│   │   ├── exceptions.py    — пусто
│   │   └── utils.py         — пусто
│   └── modules/
│       ├── users/           — модель + routes + service ✅
│       ├── parent/          — модель + routes + service ✅
│       ├── child/           — модель + routes + service ✅
│       ├── course/          — модель + routes + service ✅
│       ├── application/     — только модель
│       ├── attendance/      — только модель
│       ├── child_knowledge/ — только модель
│       ├── course_teacher/  — только модель
│       ├── group/           — только модель (с багами ⚠️)
│       ├── group_child/     — только модель (с багами ⚠️)
│       ├── lesson/          — только модель (с багами ⚠️)
│       ├── study_room/      — только модель (с багами ⚠️)
│       └── teacher/         — только модель
├── .gitignore
├── requirements.txt
├── run.py
└── README.md
```

### Фронтенд

```
MM_web_page/ (ветка develop)
├── src/
│   ├── App.tsx              — заглушка
│   ├── App.css
│   ├── main.tsx
│   ├── index.css
│   └── assets/back.gif
├── public/
├── package.json
├── vite.config.ts
├── tsconfig*.json
├── eslint.config.js
└── yarn.lock
```

---

> 📝 _Обзор подготовлен автоматически с помощью анализа исходного кода на ветках `develop` обоих репозиториев._
