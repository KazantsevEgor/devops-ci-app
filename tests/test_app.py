"""Модульные тесты HTTP-интерфейса."""

import pytest

from app import create_app


@pytest.fixture()
def client():
    """Создаёт тестовый клиент Flask."""
    app = create_app()
    app.config.update(TESTING=True)
    with app.test_client() as test_client:
        yield test_client


def test_health(client):  # pylint: disable=redefined-outer-name
    """Проверяет код и тело ответа health endpoint."""
    response = client.get("/health")
    assert response.status_code == 200
    assert response.get_json() == {"status": "ok"}


def test_index(client):  # pylint: disable=redefined-outer-name
    """Проверяет сведения о службе."""
    response = client.get("/")
    assert response.status_code == 200
    assert response.get_json() == {
        "service": "devops-ci-app",
        "version": "1.1.0-kazantsev",
        "status": "running",
    }
