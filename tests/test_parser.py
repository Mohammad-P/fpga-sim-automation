from scripts.run_sim import parse_lines


def test_parse_lines_basic():
    lines = [
        "random stuff",
        "PASS: Addr 0 => ok",
        "ERROR: Addr 1 => mismatch",
        "PASS: something else",
    ]
    passes, errors = parse_lines(lines, "PASS:", "ERROR:")
    assert passes == 2
    assert errors == 1


def test_parse_lines_custom_prefixes():
    lines = [
        "OK: a",
        "OK: b",
        "FAIL: bad",
        "note: ignored",
    ]
    passes, errors = parse_lines(lines, "OK:", "FAIL:")
    assert passes == 2
    assert errors == 1
