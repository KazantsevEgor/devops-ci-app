# devops-ci-app

Учебное Flask-приложение для практической работы № 10. CI выполняет Pylint, pytest, сборку Docker и smoke-test. При push в main публикуются теги SHA и latest в `ghcr.io/kazantsevegor/devops-ci-app`. Pull request проходит проверки без публикации.

Health endpoint `/health`, основной конвейер `.github/workflows/ci.yml`.
