
from fastapi import FastAPI, HTTPException, Depends, Query
from pydantic import BaseModel, EmailStr, Field, field_validator, ConfigDict
from typing import Literal
from datetime import datetime
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError
from sqlalchemy import text
from database import get_db

from security import (
    hash_password,
    verify_password,
    create_access_token,
    decode_access_token
)
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from models import User, Book, Favorite, BookChapter

app = FastAPI(title="QaNa API")
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")

# Advisory lock ID for role management operations
ROLE_MANAGEMENT_LOCK_ID = 762385472

def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: Session = Depends(get_db)
):
    try:
        payload = decode_access_token(token)
        user_id = int(payload.get("sub"))

    except (ValueError, TypeError):
        raise HTTPException(
            status_code=401,
            detail="Invalid or expired token",
            headers={"WWW-Authenticate": "Bearer"}
        )

    user = db.query(User).filter(User.id == user_id).first()

    if user is None:
        raise HTTPException(
            status_code=401,
            detail="User not found",
            headers={"WWW-Authenticate": "Bearer"}
        )

    return user


def require_admin(
    current_user: User = Depends(get_current_user)
):
    """
    Authorization dependency that requires the current user to have admin role.
    Returns HTTP 403 if the authenticated user is not an admin.
    """
    if current_user.role != "admin":
        raise HTTPException(
            status_code=403,
            detail="Admin access required"
        )

    return current_user

class BookCreate(BaseModel):
    title: str = Field(min_length=1, max_length=255)

    description: str | None = Field(
        default=None,
        max_length=1000
    )

    author: str = Field(min_length=1, max_length=100)
    price: float = Field(ge=0)
    genre: str = Field(min_length=1, max_length=50)

    @field_validator("title")
    @classmethod
    def validate_title(cls, value: str):
        value = value.strip()

        if not value:
            raise ValueError("Title cannot be empty or whitespace")

        return value

class BookUpdate(BaseModel):
    title: str | None = Field(
        default=None,
        min_length=1,
        max_length=255
    )

    description: str | None = Field(
        default=None,
        max_length=1000
    )

    author: str | None = Field(
        default=None,
        min_length=1,
        max_length=100
    )

    price: float | None = Field(
        default=None,
        ge=0
    )

    genre: str | None = Field(
        default=None,
        min_length=1,
        max_length=50
    )

    is_published: bool | None = None

    @field_validator("is_published", mode="before")
    @classmethod
    def reject_null_publication_status(cls, value):
        if value is None:
            raise ValueError("is_published cannot be null")
        return value
class ChapterCreate(BaseModel):
    chapter_number: int = Field(gt=0)
    title: str = Field(min_length=1, max_length=255)
    content: str = Field(min_length=1)

    @field_validator("title")
    @classmethod
    def validate_title(cls, value: str):
        value = value.strip()

        if not value:
            raise ValueError("Chapter title cannot be empty")

        return value

    @field_validator("content")
    @classmethod
    def validate_content(cls, value: str):
        if not value.strip():
            raise ValueError("Chapter content cannot be empty")

        return value.strip()


class ChapterResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    book_id: int
    chapter_number: int
    title: str
    content: str
    created_at: datetime
    updated_at: datetime
class ChapterSummaryResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    book_id: int
    chapter_number: int
    title: str
    created_at: datetime
    updated_at: datetime

    @field_validator("title")
    @classmethod
    def validate_title(cls, value: str | None):
        if value is None:
            return value

        value = value.strip()

        if not value:
            raise ValueError(
                "Title cannot be empty or whitespace"
            )

        return value
class ChapterUpdate(BaseModel):
    chapter_number: int | None = Field(default=None, gt=0)
    title: str | None = Field(default=None, min_length=1, max_length=255)
    content: str | None = Field(default=None, min_length=1)

    @field_validator("title")
    @classmethod
    def validate_title(cls, value: str | None):
        if value is None:
            return value

        value = value.strip()

        if not value:
            raise ValueError("Chapter title cannot be empty")

        return value
    @field_validator(
        "chapter_number",
        "title",
        "content",
        mode="before"
    )
    @classmethod
    def reject_null_values(cls, value):
        if value is None:
            raise ValueError("Field cannot be null")

        return value

    @field_validator("content")
    @classmethod
    def validate_content(cls, value: str | None):
        if value is None:
            return value

        if not value.strip():
            raise ValueError("Chapter content cannot be empty")

        return value.strip()

class UserCreate(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value):
        return value.strip().lower()


class UserResponse(BaseModel):
    """
    Safe user response schema.

    Excludes sensitive fields like hashed_password.
    Used for all user-returning endpoints.
    """
    model_config = ConfigDict(from_attributes=True)

    id: int
    email: str
    role: str
    created_at: datetime


class RoleUpdate(BaseModel):
    """
    Role update request schema.

    Only accepts 'reader' or 'admin' values.
    """
    role: Literal["reader", "admin"] = Field(
        description="New role for the user (must be 'reader' or 'admin')"
    )
@app.delete(
    "/books/{book_id}/chapters/{chapter_id}",
    status_code=204
)
def delete_chapter(
    book_id: int,
    chapter_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_admin)
):
    # Check whether the book exists
    book = db.query(Book).filter(
        Book.id == book_id
    ).first()

    if book is None:
        raise HTTPException(
            status_code=404,
            detail="Book not found"
        )

    # Find the chapter belonging to this book
    chapter = db.query(BookChapter).filter(
        BookChapter.id == chapter_id,
        BookChapter.book_id == book_id
    ).first()

    if chapter is None:
        raise HTTPException(
            status_code=404,
            detail="Chapter not found"
        )
    try:
        db.delete(chapter)
        db.commit()
    except Exception:
        db.rollback()
        raise

@app.get(
    "/books/{book_id}/chapters",
    response_model=list[ChapterSummaryResponse]
)
def get_book_chapters(
    book_id: int,
    db: Session = Depends(get_db)
):
    # Check whether the book exists
    book = db.query(Book).filter(
        Book.id == book_id,
        Book.is_published.is_(True)
    ).first()

    if book is None:
        raise HTTPException(
            status_code=404,
            detail="Book not found"
        )

    # Retrieve chapters in their correct reading order
    chapters = db.query(BookChapter).filter(
        BookChapter.book_id == book_id
    ).order_by(
        BookChapter.chapter_number.asc()
    ).all()

    return chapters
@app.get(
    "/books/{book_id}/chapters/{chapter_id}",
    response_model=ChapterResponse
)
def get_chapter(
    book_id: int,
    chapter_id: int,
    db: Session = Depends(get_db)
):
    # Verify that the book exists and is published
    book = db.query(Book).filter(
        Book.id == book_id,
        Book.is_published.is_(True)
    ).first()

    if book is None:
        raise HTTPException(
            status_code=404,
            detail="Book not found"
        )

    # Retrieve the requested chapter
    chapter = db.query(BookChapter).filter(
        BookChapter.id == chapter_id,
        BookChapter.book_id == book_id
    ).first()

    if chapter is None:
        raise HTTPException(
            status_code=404,
            detail="Chapter not found"
        )

    return chapter

@app.patch(
    "/books/{book_id}/chapters/{chapter_id}",
    response_model=ChapterResponse
)
def update_chapter(
    book_id: int,
    chapter_id: int,
    chapter_data: ChapterUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_admin)
):
    # Check whether the book exists
    book = db.query(Book).filter(
        Book.id == book_id
    ).first()

    if book is None:
        raise HTTPException(
            status_code=404,
            detail="Book not found"
        )

    # Find the chapter belonging to this book
    chapter = db.query(BookChapter).filter(
        BookChapter.id == chapter_id,
        BookChapter.book_id == book_id
    ).first()

    if chapter is None:
        raise HTTPException(
            status_code=404,
            detail="Chapter not found"
        )

    # Get only the fields explicitly provided
    update_data = chapter_data.model_dump(exclude_unset=True)

    if not update_data:
        raise HTTPException(
            status_code=400,
            detail="No fields provided for update"
        )

    # Apply the requested changes
    for field, value in update_data.items():
        setattr(chapter, field, value)

    try:
        db.commit()
        db.refresh(chapter)

    except IntegrityError as error:
        db.rollback()

        constraint_name = getattr(
            getattr(error.orig, "diag", None),
            "constraint_name",
            None
        )

        if constraint_name == "unique_book_chapter_number":
            raise HTTPException(
                status_code=409,
                detail="Chapter number already exists for this book"
            ) from error

        raise

    except Exception:
        db.rollback()
        raise

    return chapter

@app.post(
    "/books/{book_id}/chapters",
    response_model=ChapterResponse,
    status_code=201
)
def create_chapter(
    book_id: int,
    chapter_data: ChapterCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_admin)
):
    # Check whether the parent book exists
    book = db.query(Book).filter(
        Book.id == book_id
    ).first()

    if book is None:
        raise HTTPException(
            status_code=404,
            detail="Book not found"
        )

    # Check whether this chapter number already exists
    existing_chapter = db.query(BookChapter).filter(
        BookChapter.book_id == book_id,
        BookChapter.chapter_number == chapter_data.chapter_number
    ).first()

    if existing_chapter:
        raise HTTPException(
            status_code=409,
            detail="Chapter number already exists for this book"
        )

    new_chapter = BookChapter(
        book_id=book_id,
        chapter_number=chapter_data.chapter_number,
        title=chapter_data.title,
        content=chapter_data.content
    )

    db.add(new_chapter)

    try:
        db.commit()
        db.refresh(new_chapter)

    except IntegrityError as error:
        db.rollback()

        constraint_name = getattr(
            getattr(error.orig, "diag", None),
            "constraint_name",
            None
        )

        if constraint_name == "unique_book_chapter_number":
            raise HTTPException(
                status_code=409,
                detail="Chapter number already exists for this book"
            ) from error

        raise

    except Exception:
        db.rollback()
        raise

    return new_chapter

@app.get("/")
def home():
    return {"message": "Welcome to QaNa Backend!"}


# Get all books or filter by genre
@app.get("/books")
def get_books(
    genre: str | None = None,
    search: str | None = None,
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=20, ge=1, le=100),
    sort_by: str = Query(
        default="id",
        pattern="^(id|title|author|price|genre)$"
    ),
    order: str = Query(
        default="asc",
        pattern="^(asc|desc)$"
    ),
    db: Session = Depends(get_db)
):
    query = db.query(Book).filter(
        Book.is_published.is_(True)
    )

    # Filter by genre
    if genre:
        query = query.filter(
            Book.genre.ilike(genre)
        )

    # Search by title or author
    if search:
        query = query.filter(
            Book.title.ilike(f"%{search}%") |
            Book.author.ilike(f"%{search}%")
        )

    # Sort books
    sort_column = getattr(Book, sort_by)

    if order == "desc":
        query = query.order_by(sort_column.desc())
    else:
        query = query.order_by(sort_column.asc())

    # Apply pagination
    books = query.offset(skip).limit(limit).all()

    return books


# Get one book by ID
@app.get("/books/{book_id}")
def get_book(book_id: int, db: Session = Depends(get_db)):
    book = db.query(Book).filter(
        Book.id == book_id,
        Book.is_published.is_(True)
    ).first()

    if book is None:
        raise HTTPException(
            status_code=404,
            detail="Book not found"
        )

    return book


# Add a new book
@app.post("/books")
def create_book(
    book: BookCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_admin)
):
    new_book = Book(
    title=book.title,
    description=book.description,
    author=book.author,
    price=book.price,
    genre=book.genre
)

    db.add(new_book)
    try:
        db.commit()
        db.refresh(new_book)
    except Exception:
        db.rollback()
        raise

    return new_book


@app.get("/health")
def health_check():
    return {"status": "ok"}
# Update an existing book
@app.patch("/books/{book_id}")
def update_book(
    book_id: int,
    book_data: BookUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_admin)
):
    book = db.query(Book).filter(Book.id == book_id).first()

    if book is None:
        raise HTTPException(status_code=404, detail="Book not found")

    updates = book_data.model_dump(exclude_unset=True)
    if not updates:
        raise HTTPException(
            status_code=400,
            detail="No fields provided for update"
        )
    for field, value in updates.items():
        setattr(book, field, value)
    try:
        db.commit()
        db.refresh(book)
    except Exception:
        db.rollback()
        raise
    return book


# Delete a book
@app.delete("/books/{book_id}")
def delete_book(
    book_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_admin)
):
    book = db.query(Book).filter(Book.id == book_id).first()

    if book is None:
        raise HTTPException(status_code=404, detail="Book not found")

    db.delete(book)
    try:
       db.commit()
    except Exception:
        db.rollback()
        raise
    return {"message": "Book deleted successfully"}

@app.post("/auth/register")
def register_user(
    user_data: UserCreate,
    db: Session = Depends(get_db)
):
    # Check whether the email already exists
    existing_user = db.query(User).filter(
        User.email == user_data.email
    ).first()

    if existing_user:
        raise HTTPException(
            status_code=409,
            detail="Email already registered"
        )

    # Hash the password
    hashed_password = hash_password(user_data.password)

    # Create the user
    new_user = User(
        email=user_data.email,
        hashed_password=hashed_password
    )

    db.add(new_user)
    try:
        db.commit()
        db.refresh(new_user)
    except IntegrityError as error:
        db.rollback()
        raise HTTPException(
            status_code=409,
            detail="Email already registered"
        ) from error

    return {
        "message": "Account created successfully",
        "user": {
            "id": new_user.id,
            "email": new_user.email
        }
    }
@app.post("/auth/login")
def login_user(
    form_data: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db)
):
    email = form_data.username.strip().lower()
    user = db.query(User).filter(
        User.email == email
    ).first()

    if user is None or not verify_password(
        form_data.password,
        user.hashed_password
    ):
        raise HTTPException(
            status_code=401,
            detail="Invalid email or password"
        )

    access_token = create_access_token(user.id)

    return {
        "access_token": access_token,
        "token_type": "bearer"
    }
@app.get("/auth/me", response_model=UserResponse)
def get_my_profile(
    current_user: User = Depends(get_current_user)
):
    """
    Get current user profile.

    Returns safe user data including role.
    Password hash is never exposed.
    """
    return current_user


@app.get("/admin/books")
def list_all_books(
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(require_admin)
):
    """
    List all books, including unpublished drafts (admin only).
    """
    books = db.query(Book).order_by(
        Book.id.asc()
    ).offset(skip).limit(limit).all()

    return books

@app.get("/admin/users", response_model=list[UserResponse])
def list_users(
    db: Session = Depends(get_db),
    current_user: User = Depends(require_admin)
):
    """
    List all users (admin only).

    Returns safe user data without password hashes.
    """
    users = db.query(User).all()
    return users

@app.patch("/admin/users/{user_id}/role")
def update_user_role(
    user_id: int,
    role_data: RoleUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_admin)
):
    """
    Update a user's role with complete transaction safety.

    Security: Revalidates acting administrator AFTER acquiring lock.

    Transaction Flow:
    1. require_admin validates acting user (may become stale)
    2. Acquire advisory lock
    3. REVALIDATE acting user's role from database
    4. Load target user
    5. Validate operation
    6. Update role
    7. Commit (releases lock)
    """

    # ═══════════════════════════════════════════════════════════════
    # STEP 1: Acquire advisory lock (serializes all role changes)
    # ═══════════════════════════════════════════════════════════════
    try:
        db.execute(
            text("SELECT pg_advisory_xact_lock(:lock_id)"),
            {"lock_id": ROLE_MANAGEMENT_LOCK_ID}
        )
    except Exception:
        raise HTTPException(
            status_code=500,
            detail="Failed to acquire role management lock"
        )

    # ═══════════════════════════════════════════════════════════════
    # STEP 2: REVALIDATE acting administrator
    # Force fresh database read, ignore ORM cache
    # ═══════════════════════════════════════════════════════════════
    db.expire(current_user)  # Invalidate ORM cache

    # Reload from database
    acting_admin = db.query(User).filter(User.id == current_user.id).first()

    if not acting_admin:
        # Acting user was deleted while waiting for lock
        raise HTTPException(
            status_code=403,
            detail="Your user account no longer exists"
        )

    if acting_admin.role != "admin":
        # Acting user was demoted while waiting for lock
        raise HTTPException(
            status_code=403,
            detail="Your administrator privileges have been revoked"
        )

    # ═══════════════════════════════════════════════════════════════
    # STEP 3: Load target user (fresh read)
    # ═══════════════════════════════════════════════════════════════
    target_user = db.query(User).filter(User.id == user_id).first()

    if not target_user:
        raise HTTPException(
            status_code=404,
            detail="User not found"
        )

    # ═══════════════════════════════════════════════════════════════
    # STEP 4: No-op check
    # ═══════════════════════════════════════════════════════════════
    if target_user.role == role_data.role:
        return {
            "message": "User role unchanged",
            "user": {
                "id": target_user.id,
                "email": target_user.email,
                "role": target_user.role,
                "created_at": target_user.created_at
            }
        }

    # ═══════════════════════════════════════════════════════════════
    # STEP 5: Last-admin protection (demotions only)
    # ═══════════════════════════════════════════════════════════════
    if role_data.role == "reader" and target_user.role == "admin":
        admin_count = db.query(User).filter(User.role == "admin").count()

        if admin_count <= 1:
            raise HTTPException(
                status_code=409,
                detail="Cannot remove the last administrator. Promote another user to admin first."
            )

    # ═══════════════════════════════════════════════════════════════
    # STEP 6: Update role
    # ═══════════════════════════════════════════════════════════════
    old_role = target_user.role
    target_user.role = role_data.role

    try:
        db.commit()
        db.refresh(target_user)
    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Failed to update user role"
        )

    # ═══════════════════════════════════════════════════════════════
    # STEP 7: Response
    # ═══════════════════════════════════════════════════════════════
    is_self = acting_admin.id == user_id

    if is_self and old_role == "admin" and role_data.role == "reader":
        message = "You have demoted yourself to reader"
    else:
        message = f"User role updated to {role_data.role}"

    return {
        "message": message,
        "user": {
            "id": target_user.id,
            "email": target_user.email,
            "role": target_user.role,
            "created_at": target_user.created_at
        }
    }
@app.post("/favorites/{book_id}")
def add_favorite(
    book_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    # Check whether the book exists
    book = db.query(Book).filter(
        Book.id == book_id,
        Book.is_published.is_(True)
    ).first()

    if book is None:
        raise HTTPException(
            status_code=404,
            detail="Book not found"
        )

    # Check whether the book is already favorited
    existing_favorite = db.query(Favorite).filter(
        Favorite.user_id == current_user.id,
        Favorite.book_id == book_id
    ).first()

    if existing_favorite:
        raise HTTPException(
            status_code=409,
            detail="Book already in favorites"
        )

    # Create a new favorite
    new_favorite = Favorite(
        user_id=current_user.id,
        book_id=book_id
    )

    db.add(new_favorite)

    try:
        db.commit()
        db.refresh(new_favorite)
    except IntegrityError as error:
        db.rollback()

        raise HTTPException(
            status_code=409,
            detail="Book already in favorites"
        )

    return {
        "message": "Book added to favorites successfully",
        "favorite_id": new_favorite.id,
        "book_id": new_favorite.book_id
    }
@app.get("/favorites")
def get_my_favorites(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    favorites = db.query(Favorite).join(
       Book,
       Favorite.book_id == Book.id
).filter(
       Favorite.user_id == current_user.id,
       Book.is_published.is_(True)
).all()

    return favorites
@app.delete("/favorites/{book_id}")
def remove_favorite(
    book_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    favorite = db.query(Favorite).filter(
        Favorite.user_id == current_user.id,
        Favorite.book_id == book_id
    ).first()

    if favorite is None:
        raise HTTPException(
            status_code=404,
            detail="Favorite not found"
        )

    db.delete(favorite)
    try:
      db.commit()
    except Exception:
        db.rollback()
        raise

    return {
        "message": "Book removed from favorites successfully"
    }
