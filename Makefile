.PHONY: setup lint fmt test test-junit sim clean

setup:
\tpython3 -m venv .venv
\t. .venv/bin/activate && pip install -U pip
\t. .venv/bin/activate && pip install -r requirements.txt

lint:
\t. .venv/bin/activate && flake8 scripts

fmt:
\t. .venv/bin/activate && black scripts

test:
\t. .venv/bin/activate && pytest -q

# Produces JUnit XML for Jenkins
test-junit:
\tmkdir -p reports
\t. .venv/bin/activate && pytest --junitxml=reports/tests.xml

sim:
\tmkdir -p build reports
\t. .venv/bin/activate && python scripts/run_sim.py --config config/sim.yaml

clean:
\trm -rf .venv build reports/*
