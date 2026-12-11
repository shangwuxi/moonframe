"""Reproduce strict checks on the selected toolchain; no install or credentials."""
import subprocess,sys

def run(*args):
    print('+ '+' '.join(args),flush=True)
    subprocess.run(args,check=True)

target=sys.argv[1] if len(sys.argv)>1 else 'wasm-gc'
if target not in ('wasm-gc','wasm','js','native'):raise SystemExit('unsupported target')
version=subprocess.check_output(['moonc','-v'],text=True)
print(version,flush=True)
assert '1.0.0-rc2+ca74ebe6d' in version,'wrong compiler'
run('moon','version','--all')
run('moon','fmt','--check')
for step in ('check','build','test'):run('moon',step,'--target',target,'--deny-warn')
run(sys.executable,'tools/reference.py','--check')
for example in ('education','cad','batch'):
    run('moon','run','examples/'+example,'--target',target)
