"""Mirror a simulator process's output to the terminal and its run log."""
import subprocess
import sys


def run_with_log(command, log, *, env=None):
    """Return the simulator's exit code while streaming its combined output."""
    process = subprocess.Popen(
        command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        text=True, encoding='utf-8', errors='replace', bufsize=1, env=env,
    )
    try:
        for line in process.stdout:
            log.write(line)
            log.flush()
            sys.stdout.write(line)
            sys.stdout.flush()
        return process.wait()
    except BaseException:
        process.terminate()
        process.wait()
        raise
    finally:
        process.stdout.close()
