from invoke import task

@task
def dev(ctx):
    ctx.run("uvicorn api.main:app --reload")

@task
def test(ctx):
    ctx.run("pytest -q")

@task
def lint(ctx):
    ctx.run("ruff check .")

@task
def format(ctx):
    ctx.run("ruff format .")

@task
def migrate(ctx):
    ctx.run("python -m api.db.migrations.apply")
