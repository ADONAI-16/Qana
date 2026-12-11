"""remove redundant users id index

Revision ID: 77cc4d0db2a6
Revises: e5a3a7fa8736
Create Date: 2026-12-07 15:01:12.326151

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '77cc4d0db2a6'
down_revision: Union[str, Sequence[str], None] = 'e5a3a7fa8736'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.drop_index(
        'ix_users_id',
        table_name='users'
    )


def downgrade() -> None:
    op.create_index(
        'ix_users_id',
        'users',
        ['id'],
        unique=False
    )
