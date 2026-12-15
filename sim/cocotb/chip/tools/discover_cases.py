"""Find and validate independent cocotb case modules without importing them."""
import ast
from pathlib import Path

CASE_DIR = Path(__file__).resolve().parent.parent / 'cases'


def discover():
    found = {}
    for path in sorted(CASE_DIR.glob('test_*.py')):
        tree = ast.parse(path.read_text(), filename=str(path))
        tests = []
        for node in tree.body:
            if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                continue
            for decorator in node.decorator_list:
                call = decorator.func if isinstance(decorator, ast.Call) else decorator
                if (isinstance(call, ast.Attribute) and call.attr == 'test'
                        and isinstance(call.value, ast.Name) and call.value.id == 'cocotb'):
                    tests.append(node)
        if len(tests) != 1 or not isinstance(tests[0], ast.AsyncFunctionDef):
            raise ValueError(f'{path}: expected exactly one async @cocotb.test')
        if tests[0].name != path.stem:
            raise ValueError(f'{path}: test function must match the file name')
        found[path.stem] = f'cases.{path.stem}'
    if not found:
        raise ValueError(f'No cases found in {CASE_DIR}')
    return found


if __name__ == '__main__':
    for case in discover():
        print(case)
