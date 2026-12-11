"""
Phase 1 Testing — Admin User Management

Tests for:
- GET /auth/me
- GET /admin/users
- PATCH /admin/users/{user_id}/role
- Concurrency safety
- Regression checks

IMPORTANT: Uses isolated test database only.
"""

import sys
import os
import threading
import time


import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker


from dotenv import load_dotenv
from sqlalchemy.engine import URL

load_dotenv()

from database import Base, get_db
from main import app
from models import User, Book, BookChapter
from security import hash_password, create_access_token
TEST_DB_NAME = "qana_test_db"

TEST_DB_URL = URL.create(
    drivername="postgresql+psycopg",
    username=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    host=os.getenv("DB_HOST"),
    port=int(os.getenv("DB_PORT", "5432")),
    database=TEST_DB_NAME,
)

# Set environment to use test database
os.environ["DB_NAME"] = TEST_DB_NAME


# ============================================================================
# Test Database Setup
# ============================================================================

@pytest.fixture(scope="session")
def test_engine():
    """Create test database engine with safety validation."""
    engine = create_engine(TEST_DB_URL)

    # Verify we're connected to test database
    with engine.connect() as conn:
        result = conn.execute(text("SELECT current_database()"))
        db_name = result.scalar()

        if db_name != TEST_DB_NAME:
            pytest.fail(f"ERROR: Connected to '{db_name}', expected '{TEST_DB_NAME}'")

        if db_name == "qana_db":
            pytest.fail("CRITICAL: Connected to production database!")

    # Create tables
    Base.metadata.create_all(bind=engine)

    yield engine

    # Cleanup
    Base.metadata.drop_all(bind=engine)
    engine.dispose()


@pytest.fixture(scope="function", autouse=True)
def cleanup_database(test_engine):
    """Cleanup database before each test."""
    # Clean before test to ensure isolation
    SessionLocal = sessionmaker(bind=test_engine)
    session = SessionLocal()
    try:
        session.execute(text("TRUNCATE TABLE users RESTART IDENTITY CASCADE"))
        session.commit()
    finally:
        session.close()

    yield


@pytest.fixture(scope="function")
def db_session(test_engine):
    """Function-scoped database session."""
    SessionLocal = sessionmaker(bind=test_engine)
    session = SessionLocal()

    try:
        yield session
        session.commit()
    except Exception:
        session.rollback()
        raise
    finally:
        session.close()


@pytest.fixture(scope="function")
def client(test_engine):
    """TestClient with test database override."""
    TestSessionLocal = sessionmaker(bind=test_engine)

    def override_get_db():
        db = TestSessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db

    with TestClient(app) as test_client:
        yield test_client

    app.dependency_overrides.clear()


@pytest.fixture
def create_user(db_session):
    """Factory for creating test users."""
    def _create_user(email: str, password: str, role: str = "reader") -> User:
        user = User(
            email=email,
            hashed_password=hash_password(password),
            role=role
        )
        db_session.add(user)
        db_session.commit()
        db_session.refresh(user)
        return user

    return _create_user


@pytest.fixture
def create_book(db_session):
    """Factory for creating test books."""
    def _create_book(
        title: str,
        author: str = "Test Author",
        is_published: bool = False
    ) -> Book:
        book = Book(
            title=title,
            author=author,
            price=9.99,
            genre="Fiction",
            is_published=is_published
        )
        db_session.add(book)
        db_session.commit()
        db_session.refresh(book)
        return book

    return _create_book

@pytest.fixture
def create_chapter(db_session):
    def _create_chapter(
        book: Book,
        chapter_number: int = 1,
        title: str = "Test Chapter",
        content: str = "This is test chapter content."
    ) -> BookChapter:
        chapter = BookChapter(
            book_id=book.id,
            chapter_number=chapter_number,
            title=title,
            content=content
        )

        db_session.add(chapter)
        db_session.commit()
        db_session.refresh(chapter)

        return chapter

    return _create_chapter

@pytest.fixture
def get_auth_headers():
    """Factory for generating auth headers."""
    def _get_auth_headers(user: User) -> dict:
        token = create_access_token(user.id)
        return {"Authorization": f"Bearer {token}"}

    return _get_auth_headers


# ============================================================================
# Test 1: GET /auth/me
# ============================================================================

class TestAuthMe:
    """Test /auth/me endpoint."""

    def test_reader_gets_own_profile(self, client, create_user, get_auth_headers):
        """Authenticated reader receives their own safe profile."""
        reader = create_user("reader@test.com", "password", "reader")

        response = client.get("/auth/me", headers=get_auth_headers(reader))

        assert response.status_code == 200
        data = response.json()

        assert data["id"] == reader.id
        assert data["email"] == "reader@test.com"
        assert data["role"] == "reader"
        assert "created_at" in data
        assert "hashed_password" not in data
        assert "password" not in data

    def test_admin_gets_own_profile(self, client, create_user, get_auth_headers):
        """Authenticated admin receives their own safe profile."""
        admin = create_user("admin@test.com", "password", "admin")

        response = client.get("/auth/me", headers=get_auth_headers(admin))

        assert response.status_code == 200
        data = response.json()

        assert data["id"] == admin.id
        assert data["email"] == "admin@test.com"
        assert data["role"] == "admin"
        assert "created_at" in data
        assert "hashed_password" not in data

    def test_unauthenticated_returns_401(self, client):
        """Unauthenticated request returns 401."""
        response = client.get("/auth/me")

        assert response.status_code == 401


# ============================================================================
# Test 2: GET /admin/users
# ============================================================================

class TestAdminUsersList:
    """Test /admin/users endpoint."""

    def test_admin_receives_user_list(self, client, create_user, get_auth_headers):
        """Admin receives the user list."""
        admin = create_user("admin@test.com", "password", "admin")
        reader1 = create_user("reader1@test.com", "password", "reader")
        reader2 = create_user("reader2@test.com", "password", "reader")

        response = client.get("/admin/users", headers=get_auth_headers(admin))

        assert response.status_code == 200
        data = response.json()

        assert isinstance(data, list)
        assert len(data) == 3

        # Verify safe fields only
        for user in data:
            assert "id" in user
            assert "email" in user
            assert "role" in user
            assert "created_at" in user
            assert "hashed_password" not in user
            assert "password" not in user

    def test_reader_receives_403(self, client, create_user, get_auth_headers):
        """Reader receives 403."""
        reader = create_user("reader@test.com", "password", "reader")

        response = client.get("/admin/users", headers=get_auth_headers(reader))

        assert response.status_code == 403
        assert response.json()["detail"] == "Admin access required"

    def test_unauthenticated_receives_401(self, client):
        """Unauthenticated request receives 401."""
        response = client.get("/admin/users")

        assert response.status_code == 401


# ============================================================================
# Test 3: PATCH /admin/users/{user_id}/role
# ============================================================================

class TestRoleManagement:
    """Test role management endpoint."""

    def test_admin_promotes_reader(self, client, create_user, get_auth_headers, db_session):
        """Admin successfully promotes a reader."""
        admin = create_user("admin@test.com", "password", "admin")
        reader = create_user("reader@test.com", "password", "reader")

        response = client.patch(
            f"/admin/users/{reader.id}/role",
            json={"role": "admin"},
            headers=get_auth_headers(admin)
        )

        assert response.status_code == 200
        data = response.json()

        assert "message" in data
        assert data["user"]["role"] == "admin"

        # Verify in database
        db_session.refresh(reader)
        assert reader.role == "admin"

    def test_admin_demotes_admin_when_multiple_exist(
        self, client, create_user, get_auth_headers, db_session
    ):
        """Admin successfully demotes another admin when at least two admins exist."""
        admin1 = create_user("admin1@test.com", "password", "admin")
        admin2 = create_user("admin2@test.com", "password", "admin")

        response = client.patch(
            f"/admin/users/{admin2.id}/role",
            json={"role": "reader"},
            headers=get_auth_headers(admin1)
        )

        assert response.status_code == 200
        data = response.json()

        assert data["user"]["role"] == "reader"

        # Verify in database
        db_session.refresh(admin2)
        assert admin2.role == "reader"

    def test_reader_cannot_change_roles(self, client, create_user, get_auth_headers):
        """Reader cannot change roles."""
        admin = create_user("admin@test.com", "password", "admin")
        reader = create_user("reader@test.com", "password", "reader")

        response = client.patch(
            f"/admin/users/{admin.id}/role",
            json={"role": "reader"},
            headers=get_auth_headers(reader)
        )

        assert response.status_code == 403

    def test_unauthenticated_cannot_change_roles(self, client, create_user):
        """Unauthenticated user cannot change roles."""
        admin = create_user("admin@test.com", "password", "admin")

        response = client.patch(
            f"/admin/users/{admin.id}/role",
            json={"role": "reader"}
        )

        assert response.status_code == 401

    def test_invalid_role_returns_422(self, client, create_user, get_auth_headers):
        """Invalid role returns 422."""
        admin = create_user("admin@test.com", "password", "admin")
        reader = create_user("reader@test.com", "password", "reader")

        response = client.patch(
            f"/admin/users/{reader.id}/role",
            json={"role": "superadmin"},
            headers=get_auth_headers(admin)
        )

        assert response.status_code == 422

    def test_nonexistent_user_returns_404(self, client, create_user, get_auth_headers):
        """Nonexistent user returns 404."""
        admin = create_user("admin@test.com", "password", "admin")

        response = client.patch(
            "/admin/users/99999/role",
            json={"role": "admin"},
            headers=get_auth_headers(admin)
        )

        assert response.status_code == 404

    def test_no_op_role_change(self, client, create_user, get_auth_headers):
        """Updating a role to its existing value returns unchanged response."""
        admin = create_user("admin@test.com", "password", "admin")

        response = client.patch(
            f"/admin/users/{admin.id}/role",
            json={"role": "admin"},
            headers=get_auth_headers(admin)
        )

        assert response.status_code == 200
        data = response.json()

        assert "unchanged" in data["message"].lower()
        assert data["user"]["role"] == "admin"

    def test_last_admin_cannot_be_demoted(self, client, create_user, get_auth_headers, db_session):
        """The last administrator cannot be demoted; expect 409."""
        admin = create_user("admin@test.com", "password", "admin")

        response = client.patch(
            f"/admin/users/{admin.id}/role",
            json={"role": "reader"},
            headers=get_auth_headers(admin)
        )

        assert response.status_code == 409
        assert "last administrator" in response.json()["detail"].lower()

        # Verify admin role unchanged
        db_session.refresh(admin)
        assert admin.role == "admin"

    def test_admin_can_demote_self_when_another_exists(
        self, client, create_user, get_auth_headers, db_session
    ):
        """An administrator can demote themselves when another administrator exists."""
        admin1 = create_user("admin1@test.com", "password", "admin")
        admin2 = create_user("admin2@test.com", "password", "admin")

        response = client.patch(
            f"/admin/users/{admin1.id}/role",
            json={"role": "reader"},
            headers=get_auth_headers(admin1)
        )

        assert response.status_code == 200
        data = response.json()

        assert "demoted yourself" in data["message"].lower()
        assert data["user"]["role"] == "reader"

        # Verify in database
        db_session.refresh(admin1)
        assert admin1.role == "reader"

    def test_demoted_admin_cannot_perform_admin_operations(
        self, client, create_user, get_auth_headers, db_session
    ):
        """The demoted administrator cannot perform another admin-only operation afterward."""
        admin1 = create_user("admin1@test.com", "password", "admin")
        admin2 = create_user("admin2@test.com", "password", "admin")
        reader = create_user("reader@test.com", "password", "reader")

        # Demote admin1
        client.patch(
            f"/admin/users/{admin1.id}/role",
            json={"role": "reader"},
            headers=get_auth_headers(admin2)
        )

        db_session.refresh(admin1)
        assert admin1.role == "reader"

        # Try to perform admin operation with demoted admin's token
        response = client.patch(
            f"/admin/users/{reader.id}/role",
            json={"role": "admin"},
            headers=get_auth_headers(admin1)
        )

        assert response.status_code == 403


# ============================================================================
# Test 4: Concurrency Safety
# ============================================================================

ROLE_MANAGEMENT_LOCK_ID = 762385472  # must match main.py constant


class TestConcurrency:
    """Test concurrent role changes with deterministic lock-contention proof."""

    def test_concurrent_last_admin_demotion(
        self, test_engine, create_user, db_session
    ):
        """
        Admin A demotes Admin B while Admin B simultaneously demotes Admin A.

        WHY ONLY (200, 403) OR (403, 200) ARE VALID
        ─────────────────────────────────────────────
        The endpoint calls pg_advisory_xact_lock, which is exclusive and
        transaction-scoped.  The two transactions are therefore fully
        serialised at the database level — there is no overlap in time
        during which both hold the lock.

        Suppose Admin A's transaction acquires the lock first:
          1. Admin A's tx holds the lock and demotes Admin B → commits.
          2. Admin B's tx acquires the lock.
          3. Admin B's tx reloads its own role (db.expire + fresh query).
          4. It finds role = "reader" (committed by step 1) → 403.

        The reverse ordering produces (403, 200).

        (200, 200) is structurally impossible: both transactions cannot
        hold the same exclusive advisory lock at the same time.  For both
        to succeed each would need to commit before the other reads the
        role — that cannot happen when one must wait for the other to
        release the lock first.

        (200, 409) is also impossible in this exact scenario: the second
        transaction reaches the acting-admin revalidation *before* the
        last-admin count check.  Its actor was just demoted, so it hits
        403 before it ever reaches the 409 branch.

        PROVING LOCK CONTENTION (Deterministic)
        ────────────────────────────────────────
        The test itself acquires the advisory lock on a dedicated connection
        before launching any workers.  Worker 1 starts and immediately blocks
        waiting for the lock.  A probe thread queries pg_locks and confirms
        that worker 1 is listed as a waiter (locktype='advisory', objid=
        ROLE_MANAGEMENT_LOCK_ID, granted=false).  Only then does the test
        release the lock, allowing the workers to race.

        This is not a race condition or timing-dependent observation — it is
        a guaranteed synchronization point.  Worker 1 cannot proceed until
        the test releases the lock, and the probe has a stable window in
        which to observe the blocked backend.

        No arbitrary sleeps are used as the primary synchronization mechanism.
        The probe polls pg_locks at 2 ms intervals (a minimal yield, not a
        timing workaround) with a 10-second deadline, which is far longer
        than needed but ensures the test does not hang on infrastructure
        failures.
        """
        from sqlalchemy.orm import sessionmaker as SM
        from models import User as UserModel

        # ── Create two admin accounts ──────────────────────────────────────
        admin1 = create_user("admin1@test.com", "password", "admin")
        admin2 = create_user("admin2@test.com", "password", "admin")

        token1 = create_access_token(admin1.id)
        token2 = create_access_token(admin2.id)
        admin1_id = admin1.id
        admin2_id = admin2.id

        # ── Install test-DB override for the application ───────────────────
        # sessionmaker is thread-safe; each call to ThreadSession() returns
        # an independent Session, so there is no shared mutable state.
        ThreadSession = SM(bind=test_engine)

        def override_get_db():
            db = ThreadSession()
            try:
                yield db
            finally:
                db.close()

        app.dependency_overrides[get_db] = override_get_db

        # ── Deterministic lock-contention proof ───────────────────────────
        #
        # Strategy: the TEST holds the advisory lock on a dedicated connection
        # before either worker thread starts.  Worker 1 is then launched and
        # immediately blocks inside pg_advisory_xact_lock (it cannot proceed
        # until the test releases the lock).  We confirm it is blocked by
        # querying pg_locks on a third connection, which gives an unconditional
        # proof of contention at the PostgreSQL level.  We then release the
        # test lock, allowing the two workers to race normally.
        #
        # Event timeline:
        #   test conn:  BEGIN → pg_try_advisory_xact_lock → (holds lock) ──────────────────────────────── ROLLBACK
        #   worker 1:          → start → PATCH (blocks in pg_advisory_xact_lock) ──── (lock released) → runs → done
        #   worker 2:          →        → start → PATCH                           → runs → done
        #   pg_locks probe:    →                   → SELECT pg_locks (sees waiter) → contention = True

        results              = {}   # thread_id → HTTP status code
        errors               = []   # exceptions from any thread
        contention_observed  = threading.Event()   # set when pg_locks confirms waiter
        test_lock_released   = threading.Event()   # set when test releases advisory lock

        # Open two independent raw connections that live for the duration of
        # this test; both are rolled back / closed in the finally block below.
        lock_hold_conn  = test_engine.connect()   # holds the advisory lock
        pg_locks_conn   = test_engine.connect()   # probe to query pg_locks

        try:
            # Acquire the advisory lock on lock_hold_conn.  Using
            # pg_try_advisory_xact_lock in a BEGIN block: if another test
            # somehow holds it, fail fast rather than hanging.
            lock_hold_conn.execute(text("BEGIN"))
            acquired = lock_hold_conn.execute(
                text("SELECT pg_try_advisory_xact_lock(:lid)"),
                {"lid": ROLE_MANAGEMENT_LOCK_ID},
            ).scalar()
            assert acquired, (
                "Test setup: could not acquire advisory lock on lock_hold_conn — "
                "another connection is holding it unexpectedly."
            )

            # ── Worker threads ─────────────────────────────────────────────
            def demote(thread_id, target_admin_id, token):
                try:
                    client = TestClient(app, raise_server_exceptions=False)
                    response = client.patch(
                        f"/admin/users/{target_admin_id}/role",
                        json={"role": "reader"},
                        headers={"Authorization": f"Bearer {token}"},
                    )
                    results[thread_id] = response.status_code
                except Exception as exc:
                    errors.append(exc)

            # ── Lock-waiter probe ──────────────────────────────────────────
            def probe_pg_locks():
                """
                Poll pg_locks until at least one backend is waiting for the
                role-management advisory lock, then signal contention_observed.
                Also waits for test_lock_released so it stays alive long enough
                to confirm that the workers complete normally afterward.
                """
                try:
                    deadline = time.monotonic() + 10.0
                    while time.monotonic() < deadline:
                        # pg_locks is session-level and needs no transaction.
                        row = pg_locks_conn.execute(
                            text(
                                "SELECT COUNT(*) FROM pg_locks "
                                "WHERE locktype = 'advisory' "
                                "  AND objid = :lid "
                                "  AND NOT granted"
                            ),
                            {"lid": ROLE_MANAGEMENT_LOCK_ID},
                        ).scalar()
                        if row and row > 0:
                            contention_observed.set()
                            return
                        time.sleep(0.002)   # 2 ms poll — not a sleep-based sync
                except Exception as exc:
                    errors.append(exc)

            # Start the probe and worker 1 immediately.  Worker 1 will block
            # on pg_advisory_xact_lock because the test holds it.
            tp = threading.Thread(target=probe_pg_locks, daemon=True)
            t1 = threading.Thread(
                target=demote, args=(1, admin2_id, token1), daemon=True
            )
            tp.start()
            t1.start()

            # Wait for the probe to confirm worker 1 is blocked (or timeout).
            # 5-second timeout is generous; the block should be instant.
            contention_proven = contention_observed.wait(timeout=5)

            # Start worker 2 now — it will also block behind the same lock.
            t2 = threading.Thread(
                target=demote, args=(2, admin1_id, token2), daemon=True
            )
            t2.start()

            # Release the advisory lock.  Both workers now race to acquire it.
            lock_hold_conn.execute(text("ROLLBACK"))
            test_lock_released.set()

            # Collect results.
            t1.join(timeout=15)
            t2.join(timeout=15)
            tp.join(timeout=5)

        finally:
            app.dependency_overrides.pop(get_db, None)
            try:
                lock_hold_conn.close()
            except Exception:
                pass
            try:
                pg_locks_conn.close()
            except Exception:
                pass

        # ── Basic thread health ────────────────────────────────────────────
        assert not errors, f"Thread/probe error(s): {errors}"
        assert not t1.is_alive(), "Worker thread 1 did not finish in time"
        assert not t2.is_alive(), "Worker thread 2 did not finish in time"
        assert not tp.is_alive(), "Probe thread did not finish in time"

        status1 = results.get(1)
        status2 = results.get(2)

        assert status1 is not None, "Worker thread 1 produced no HTTP result"
        assert status2 is not None, "Worker thread 2 produced no HTTP result"

        # ── Lock-contention assertion ──────────────────────────────────────
        # This is now deterministic: the test held the lock before either
        # worker started, so worker 1 was guaranteed to be waiting.  If the
        # probe did not observe a waiter within 5 seconds, something is wrong
        # with the test infrastructure itself.
        assert contention_proven, (
            "Lock contention was NOT observed in pg_locks within 5 seconds. "
            "Worker 1 should have been blocked waiting for the advisory lock "
            "held by the test connection. Check database connectivity or "
            "whether ROLE_MANAGEMENT_LOCK_ID matches main.py."
        )

        # ── Outcome assertions ─────────────────────────────────────────────
        # Only (200, 403) and (403, 200) are valid.  See docstring for proof.
        valid = {(200, 403), (403, 200)}
        assert (status1, status2) in valid, (
            f"Unexpected HTTP response pair — "
            f"thread1(A demotes B)={status1}, thread2(B demotes A)={status2}.\n"
            f"Only (200, 403) or (403, 200) are possible: the advisory lock "
            f"serialises both transactions; the second always finds its own "
            f"actor already demoted and must return 403."
        )

        # ── Exact database state ───────────────────────────────────────────
        verify = SM(bind=test_engine)()
        try:
            a1 = verify.query(UserModel).filter(UserModel.id == admin1_id).first()
            a2 = verify.query(UserModel).filter(UserModel.id == admin2_id).first()
        finally:
            verify.close()

        assert a1 is not None, "Admin1 record missing from database"
        assert a2 is not None, "Admin2 record missing from database"

        # Exactly one admin, exactly one reader.
        roles = {a1.role, a2.role}
        assert roles == {"admin", "reader"}, (
            f"Expected one admin and one reader; got admin1.role={a1.role!r}, "
            f"admin2.role={a2.role!r}"
        )

        admin_count = sum(1 for u in (a1, a2) if u.role == "admin")
        assert admin_count == 1, f"Expected exactly 1 admin; found {admin_count}"

        # ── Cross-check HTTP responses against DB ──────────────────────────
        # The thread that got 200 demoted the other; the thread that got 403
        # was the one that was demoted.  Verify which is which.
        if status1 == 200:
            # Thread 1 (admin1) demoted admin2 successfully.
            assert a2.role == "reader", (
                f"Thread 1 returned 200 (demoted admin2) but admin2.role={a2.role!r}"
            )
            assert a1.role == "admin", (
                f"Thread 1 returned 200 but admin1.role={a1.role!r} (should still be admin)"
            )
        else:
            # Thread 2 (admin2) demoted admin1 successfully.
            assert a1.role == "reader", (
                f"Thread 2 returned 200 (demoted admin1) but admin1.role={a1.role!r}"
            )
            assert a2.role == "admin", (
                f"Thread 2 returned 200 but admin2.role={a2.role!r} (should still be admin)"
            )

        # ── Final summary (visible in -v -s output) ────────────────────────
        winner = 1 if status1 == 200 else 2
        print(
            f"\n[concurrency] statuses: thread1={status1}, thread2={status2} | "
            f"lock contention proven in pg_locks: {contention_proven} | "
            f"winner thread: {winner} | "
            f"admin1.role={a1.role!r}, admin2.role={a2.role!r}"
        )


# ============================================================================
# Test 5: Regression Tests
# ============================================================================

class TestRegression:
    """Ensure existing functionality still works."""

    def test_public_book_endpoints_work(self, client, create_book):
        """Public book GET endpoints still work."""
        book = create_book("Test Book", is_published=True)

        # GET /books
        response = client.get("/books")
        assert response.status_code == 200

        # GET /books/{book_id}
        response = client.get(f"/books/{book.id}")
        assert response.status_code == 200
        assert response.json()["title"] == "Test Book"

    def test_book_management_authorization(
        self, client, create_user, create_book, get_auth_headers
    ):
        """Reader/admin access to existing book-management endpoints remains correct."""
        admin = create_user("admin@test.com", "password", "admin")
        reader = create_user("reader@test.com", "password", "reader")

        # Admin can create book
        response = client.post(
            "/books",
            json={
                "title": "New Book",
                "author": "Test Author",
                "price": 9.99,
                "genre": "Fiction"
            },
            headers=get_auth_headers(admin)
        )
        assert response.status_code == 200

        # Reader cannot create book
        response = client.post(
            "/books",
            json={
                "title": "Another Book",
                "author": "Test Author",
                "price": 9.99,
                "genre": "Fiction"
            },
            headers=get_auth_headers(reader)
        )
        assert response.status_code == 403

    def test_favorites_authorization_works(
        self, client, create_user, create_book, get_auth_headers
    ):
        """Existing favorites authorization still works."""
        reader = create_user("reader@test.com", "password", "reader")
        book = create_book("Test Book", is_published=True)

        # Reader can add favorite
        response = client.post(
            f"/favorites/{book.id}",
            headers=get_auth_headers(reader)
        )
        assert response.status_code == 200

        # Reader can list favorites
        response = client.get(
            "/favorites",
            headers=get_auth_headers(reader)
        )
        assert response.status_code == 200


if __name__ == "__main__":
    # Verify test database before running
    print(f"Test database: {TEST_DB_NAME}")
    print(f"Production database: qana_db")
    print("=" * 60)

    # Run pytest
    pytest.main([__file__, "-v", "--tb=short"])
def test_public_book_list_only_returns_published_books(
    client,
    create_book
):
    published_book = create_book(
        title="Published Book",
        is_published=True
    )

    unpublished_book = create_book(
        title="Unpublished Book",
        is_published=False
    )

    response = client.get("/books")

    assert response.status_code == 200

    book_titles = [
        book["title"]
        for book in response.json()
    ]

    assert "Published Book" in book_titles
    assert "Unpublished Book" not in book_titles
def test_unpublished_book_cannot_be_accessed(
    client,
    create_book
):
    unpublished_book = create_book(
        title="Private Book",
        is_published=False
    )

    response = client.get(
        f"/books/{unpublished_book.id}"
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Book not found"
def test_unpublished_book_chapters_cannot_be_accessed(
    client,
    create_book,
    create_chapter
):
    unpublished_book = create_book(
        title="Unpublished Book",
        is_published=False
    )

    create_chapter(
        book=unpublished_book,
        title="Hidden Chapter"
    )

    response = client.get(
        f"/books/{unpublished_book.id}/chapters"
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Book not found"
def test_unpublished_book_chapter_content_cannot_be_accessed(
    client,
    create_book,
    create_chapter
):
    unpublished_book = create_book(
        title="Unpublished Book",
        is_published=False
    )

    chapter = create_chapter(
        book=unpublished_book,
        title="Hidden Chapter",
        content="This content must remain inaccessible."
    )

    response = client.get(
        f"/books/{unpublished_book.id}/chapters/{chapter.id}"
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Book not found"
def test_published_book_chapter_content_is_accessible(
    client,
    create_book,
    create_chapter
):
    published_book = create_book(
        title="Published Book",
        is_published=True
    )

    chapter = create_chapter(
        book=published_book,
        title="Chapter One",
        content="Welcome to the first chapter."
    )

    response = client.get(
        f"/books/{published_book.id}/chapters/{chapter.id}"
    )

    assert response.status_code == 200

    data = response.json()

    assert data["title"] == "Chapter One"
    assert data["content"] == "Welcome to the first chapter."
    assert data["book_id"] == published_book.id
def test_chapter_cannot_be_accessed_through_wrong_book(
    client,
    create_book,
    create_chapter
):
    first_book = create_book(
        title="First Book",
        is_published=True
    )

    second_book = create_book(
        title="Second Book",
        is_published=True
    )

    chapter = create_chapter(
        book=second_book,
        title="Second Book Chapter"
    )

    response = client.get(
        f"/books/{first_book.id}/chapters/{chapter.id}"
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Chapter not found"
def test_admin_can_publish_book(
    client,
    create_user,
    create_book,
    get_auth_headers
):
    admin = create_user(
        email="publisher@test.com",
        password="testpassword123",
        role="admin"
    )

    book = create_book(
        title="Book Ready for Publication",
        is_published=False
    )

    response = client.patch(
        f"/books/{book.id}",
        json={"is_published": True},
        headers=get_auth_headers(admin)
    )

    assert response.status_code == 200
    assert response.json()["is_published"] is True
def test_reader_cannot_publish_book(
    client,
    create_user,
    create_book,
    get_auth_headers
):
    reader = create_user(
        email="reader@test.com",
        password="testpassword123",
        role="reader"
    )

    book = create_book(
        title="Unpublished Book",
        is_published=False
    )

    response = client.patch(
        f"/books/{book.id}",
        json={"is_published": True},
        headers=get_auth_headers(reader)
    )

    assert response.status_code == 403
def test_unauthenticated_user_cannot_publish_book(
    client,
    create_book
):
    book = create_book(
        title="Unpublished Book",
        is_published=False
    )

    response = client.patch(
        f"/books/{book.id}",
        json={"is_published": True}
    )

    assert response.status_code == 401
def test_book_publication_status_cannot_be_null(
    client,
    create_user,
    create_book,
    get_auth_headers
):
    admin = create_user(
        email="admin-null@test.com",
        password="testpassword123",
        role="admin"
    )

    book = create_book(
        title="Test Book",
        is_published=False
    )

    response = client.patch(
        f"/books/{book.id}",
        json={"is_published": None},
        headers=get_auth_headers(admin)
    )

    assert response.status_code == 422
def test_admin_can_unpublish_book(
    client,
    create_user,
    create_book,
    get_auth_headers
):
    admin = create_user(
        email="unpublisher@test.com",
        password="testpassword123",
        role="admin"
    )

    book = create_book(
        title="Published Book",
        is_published=True
    )

    response = client.patch(
        f"/books/{book.id}",
        json={"is_published": False},
        headers=get_auth_headers(admin)
    )

    assert response.status_code == 200
    assert response.json()["is_published"] is False
def test_unpublished_book_disappears_from_public_list(
    client,
    create_user,
    create_book,
    get_auth_headers
):
    admin = create_user(
        email="publisher-list@test.com",
        password="testpassword123",
        role="admin"
    )

    book = create_book(
        title="Book To Unpublish",
        is_published=True
    )

    # Confirm the book is initially visible.
    initial_response = client.get("/books")

    assert initial_response.status_code == 200
    assert any(
        item["id"] == book.id
        for item in initial_response.json()
    )

    # Unpublish the book.
    update_response = client.patch(
        f"/books/{book.id}",
        json={"is_published": False},
        headers=get_auth_headers(admin)
    )

    assert update_response.status_code == 200

    # Confirm it is no longer publicly visible.
    final_response = client.get("/books")

    assert final_response.status_code == 200
    assert all(
        item["id"] != book.id
        for item in final_response.json()
    )
def test_unpublished_book_disappears_from_favorites(
    client,
    create_user,
    create_book,
    get_auth_headers
):
    admin = create_user(
        email="favorite-admin@test.com",
        password="testpassword123",
        role="admin"
    )

    reader = create_user(
        email="favorite-reader@test.com",
        password="testpassword123",
        role="reader"
    )

    book = create_book(
        title="Favorite Book",
        is_published=True
    )

    reader_headers = get_auth_headers(reader)
    admin_headers = get_auth_headers(admin)

    # Reader favorites the published book.
    favorite_response = client.post(
        f"/favorites/{book.id}",
        headers=reader_headers
    )

    assert favorite_response.status_code == 200

    # Confirm the book appears in favorites.
    initial_response = client.get(
        "/favorites",
        headers=reader_headers
    )

    assert initial_response.status_code == 200
    assert any(
        item["book_id"] == book.id
        for item in initial_response.json()
    )

    # Admin unpublishes the book.
    update_response = client.patch(
        f"/books/{book.id}",
        json={"is_published": False},
        headers=admin_headers
    )

    assert update_response.status_code == 200

    # The book must disappear from favorites.
    final_response = client.get(
        "/favorites",
        headers=reader_headers
    )

    assert final_response.status_code == 200
    assert all(
        item["book_id"] != book.id
        for item in final_response.json()
    )
def test_reader_cannot_unpublish_book(
    client,
    create_user,
    create_book,
    get_auth_headers
):
    reader = create_user(
        email="reader-unpublish@test.com",
        password="testpassword123",
        role="reader"
    )

    book = create_book(
        title="Published Book",
        is_published=True
    )

    response = client.patch(
        f"/books/{book.id}",
        json={"is_published": False},
        headers=get_auth_headers(reader)
    )
    assert response.status_code == 403
