"""optimize database indexes

Revision ID: e5a3a7fa8736
Revises: dc90faeda20d
Create Date: 2026-12-07 14:54:00.500193

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'e5a3a7fa8736'
down_revision: Union[str, Sequence[str], None] = 'dc90faeda20d'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_index(
        'ix_favorites_book_id',
        'favorites',
        ['book_id'],
        unique=False
    )


def downgrade() -> None:
    op.drop_index(
        'ix_favorites_book_id',
        table_name='favorites'
    )