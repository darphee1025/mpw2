"""Shared primitives for archiving simulator wave evidence."""
import os
from pathlib import Path
import shutil
import subprocess


def archive_artifacts(archive, artifacts):
    """Move a run's available artifacts together and report missing sources."""
    missing = []
    for source, destination in artifacts:
        if source.exists():
            shutil.move(str(source), archive / destination)
        else:
            missing.append(source.name)
    return missing


def replace_relative_link(link, target):
    """Atomically replace a symlink without overwriting a real file."""
    link = Path(link)
    if os.path.lexists(link) and not link.is_symlink():
        raise FileExistsError(f'Refusing to replace {link}')
    temporary = link.with_name(f'.{link.name}.{os.getpid()}')
    temporary.symlink_to(os.path.relpath(target, link.parent.resolve()), target_is_directory=True)
    os.replace(temporary, link)


def git_provenance():
    def git(*args):
        proc = subprocess.run(['git', *args], capture_output=True, text=True, check=False)
        return proc.stdout.strip() if proc.returncode == 0 else None

    status = git('status', '--porcelain')
    return git('rev-parse', 'HEAD'), None if status is None else bool(status)
