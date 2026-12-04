import ast
import pathlib
import shutil
import tempfile

from pwncli.commands import cmd_template


CURDIR = pathlib.Path(__file__).parent
SRCDIR = CURDIR / "../sources"


class _Ctx:
    def vlog(self, *_args, **_kwargs):
        return None


def test_generate_pwn_exp_uu64_escape(monkeypatch):
    with tempfile.TemporaryDirectory() as tmpdir:
        tmpdir = pathlib.Path(tmpdir)
        shutil.copyfile(SRCDIR / "pwn", tmpdir / "pwn")
        shutil.copyfile(SRCDIR / "libc-2.31.so", tmpdir / "libc-2.31.so")

        monkeypatch.setattr(cmd_template, "which", lambda _name: None)

        cmd_template.generate_pwn_exp(_Ctx(), str(tmpdir))

        data = (tmpdir / "exp_pwn.py").read_bytes()
        assert b"\x00" not in data
        assert b'uu64 = lambda recvlen: u64(r(recvlen).ljust(8, b"' + bytes([0x5c]) + b'x00"))' in data

        tree = ast.parse(data.decode())
        leak_assignment = next(
            node for node in tree.body
            if isinstance(node, ast.Assign)
            and any(isinstance(target, ast.Name) and target.id == "leak" for target in node.targets)
        )
        messages = []

        class _Log:
            def info(self, message):
                messages.append(message)

        namespace = {"log": _Log()}
        exec(compile(ast.Module(body=[leak_assignment], type_ignores=[]), "exp_pwn.py", "exec"), namespace)
        namespace["leak"]("name", 0x42)

        assert messages == [f"{chr(27)}[1;36mname{chr(27)}[0m ===> {chr(27)}[1;33m0x42{chr(27)}[0m"]
