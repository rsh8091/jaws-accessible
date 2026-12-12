"""Real-engine statistics persistence tests; only generated dist fixtures are used."""
from pathlib import Path
import os, struct, subprocess, uuid, threading, queue, time

repo = Path(__file__).resolve().parents[1]
exe = repo / 'bin/HELLO.exe'
root = repo / 'dist' / ('season-stats-' + uuid.uuid4().hex)
root.mkdir()
path = root / 'season.SCD'
record = bytearray(52)
for field, value in {0:1,1:2,2:1,3:1,5:5,6:1,7:3,8:3,9:1,10:1,15:1905,16:10,17:11,18:2025}.items():
    struct.pack_into('<h', record, field*2, value)
record[42:47] = record[47:52] = b'2025 '
third = bytearray(record);struct.pack_into('<h',third,2,3)
initial = record*2 + third
path.write_bytes(initial)
env = dict(os.environ, COURTSIDE_SCHEDULE_TEST_FILE=str(path))
args = [str(exe), '--accessible', '--accessible-test', '--accessible-schedule-test', '--accessible-turnover-diagnostic']
setup = ['1','','1','1']
leave = ['0','0','4']
def game(number):
    return ['3','2','','6',str(number),str(number),'1'] + setup
def run(label, commands):
    result = subprocess.run(args, input='\n'.join(commands)+'\n', capture_output=True, text=True, cwd=exe.parent, env=env, timeout=120, creationflags=subprocess.CREATE_NO_WINDOW)
    (root/(label+'.out')).write_text(result.stdout)
    assert result.returncode == 0, (label,result.stderr)
    assert 'Exiting Courtside College Basketball.' in result.stdout, label
    return result.stdout
def snapshot():
    folders = sorted(Path(str(path)+'.stats').iterdir(), key=lambda p:int(p.name))
    return next(p for p in reversed(folders) if (p/'READY').exists() and (p/'RESULT.SCD').read_bytes()==path.read_bytes())
def check_games(count):
    folder = snapshot()
    names = (folder/'FILES').read_text().splitlines()
    assert len(names)==4
    for name in names[::2]:
        totals=(folder/name).read_text().splitlines()
        history=(folder/(name+'S')).read_text().splitlines()
        assert len(totals)==271 and len(history)==801
        assert int(history[0])==count
        assert float(totals[249])==sum(map(float,history[1:1+count]))
        assert float(totals[265])==sum(map(float,history[201:201+count]))

# Fail filesystem staging, then release it and retry the SAME finished game.
blocker=Path(str(path)+'.stats');blocker.write_text('temporary test obstruction')
p=subprocess.Popen(args, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, cwd=exe.parent, env=env, creationflags=subprocess.CREATE_NO_WINDOW)
messages=queue.Queue()
def collect(stream):
    while chunk := os.read(stream.fileno(),4096): messages.put(chunk)
threading.Thread(target=collect,args=(p.stdout,),daemon=True).start()
threading.Thread(target=collect,args=(p.stderr,),daemon=True).start()
output=b''
try:
    p.stdin.write(('\n'.join(game(1)+['1'])+'\n').encode());p.stdin.flush()
    deadline=time.monotonic()+120
    while b'Result was not saved.' not in output:
        assert time.monotonic()<deadline and p.poll() is None,'Retry prompt not reached'
        try: output+=messages.get(timeout=.1)
        except queue.Empty: pass
    assert path.read_bytes()==initial
    blocker.unlink()
    # Simulate a process interrupted after staging but before SCD commit.
    orphan=blocker/'1';orphan.mkdir(parents=True)
    (orphan/'READY').write_text('1');(orphan/'BEFORE.SCD').write_bytes(initial)
    (orphan/'RESULT.SCD').write_bytes(b'uncommitted result')
    p.stdin.write(('\n'.join(['1','']+leave)+'\n').encode());p.stdin.flush();p.stdin.close()
    assert p.wait(timeout=60)==0
    while not messages.empty(): output+=messages.get()
    (root/'retry.out').write_bytes(output)
finally:
    if p.poll() is None:p.kill();p.wait()
check_games(1);print('PASS: failed statistics staging then retry counts once')
assert 'Season statistics saved for both teams.' in run('second',game(2)+['1','']+leave)
check_games(2);print('PASS: reopen and accumulate second game')
assert 'Season statistics saved for both teams.' in run('new-opponent',game(3)+['1','']+leave)
folder=snapshot();names=(folder/'FILES').read_text().splitlines()
assert len(names)==6
assert sorted(int((folder/name).read_text().splitlines()[0]) for name in names if name.endswith('S'))==[1,2,3]
print('PASS: new opponent starts fresh while other teams retain totals')

commands=['3','2','','5','1','','','6','1','1','1']+setup+['1','']+leave
assert 'Reset saved.' in run('reset-replay',commands)
check_games(1);print('PASS: reset and replay starts fresh totals')

# A mismatched roster must not be silently merged with a different player.
folder=snapshot();stat=(folder/(folder/'FILES').read_text().splitlines()[0])
original=stat.read_bytes();lines=original.decode().splitlines();lines[1]='"Wrong player"';stat.write_text('\n'.join(lines)+'\n')
before=path.read_bytes()
output=run('roster-mismatch',game(2)+['1','0','']+leave)
assert 'Season statistics cannot be extended.' in output and path.read_bytes()==before
stat.write_bytes(original);print('PASS: roster mismatch preserves saved schedule')

# Upstream supports only 100 history entries; do not overwrite entry 100.
history=Path(str(stat)+'S');original=history.read_bytes();lines=original.decode().splitlines();lines[0]='100';history.write_text('\n'.join(lines)+'\n')
output=run('history-limit',game(2)+['1','0','']+leave)
assert '100-game history limit' in output and path.read_bytes()==before
history.write_bytes(original);print('PASS: history capacity is enforced')

manifest=folder/'FILES';original=manifest.read_bytes();manifest.unlink()
output=run('missing-manifest',game(2)+['1','0','']+leave)
assert 'Result was not saved.' in output and path.read_bytes()==before
manifest.write_bytes(original);print('PASS: missing checkpoint manifest blocks save')

changed=bytearray(before);struct.pack_into('<h',changed,52+32,11);path.write_bytes(changed)
output=run('changed-schedule',game(2)+['1','0','']+leave)
assert 'Season statistics do not match this schedule.' in output and path.read_bytes()==changed
print('PASS: externally edited schedule does not mix statistics')
print('Artifacts:',root)
