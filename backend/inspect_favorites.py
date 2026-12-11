from database import SessionLocal
from models import User, Book, Favorite

db = SessionLocal()

try:
    favorite = db.query(Favorite).first()

    print("Favorite ID:", favorite.id)
    print("User email:", favorite.user.email)
    print("Book title:", favorite.book.title)

    print("User's favorites:", len(favorite.user.favorites))
    print("Book's favorites:", len(favorite.book.favorites))

finally:
    db.close()