"""Generate and solve a two-panel laminate modal updating benchmark."""
from pathlib import Path
import argparse
import csv
import numpy as np
from verify_linear_modal_springs import (BDF, OP2, run_solver, convert_to_sol200,
                                        _update_bdf_parameter_values)


def build(source, deck):
    lines = source.read_text(encoding="latin1").splitlines()
    m = BDF(debug=False)
    for i, line in enumerate(lines):
        if line.startswith("MAT1 "):
            m.add_card([line], "MAT1", is_list=False)
        if line.startswith("PCOMP ") and int(line[8:16]) == 1:
            m.add_card(lines[i:i+3], "PCOMP", is_list=False)
    m.add_pcomp(2, [8, 2, 3, 2, 8], [.006]*5, thetas=[0.]*5)
    m.add_pbush(101, [2.e7, 2.e7, 2.e5, 800., 800., 800.], [0.]*6, [0.]*6)
    m.add_pelas(102, 1.5e5)

    def node(panel, i, j):
        return 1 + panel*825 + j*33 + i

    for panel in range(2):
        for j in range(25):
            for i in range(33):
                m.add_grid(node(panel,i,j), [round(panel*3.3+i*.1, 3), round(j*.1, 3), 0.],
                           ps="123456" if not panel and not i else "")
        for j in range(24):
            for i in range(32):
                n = node(panel,i,j)
                m.add_cquad4(1+panel*768+j*32+i, panel+1, [n,n+1,n+34,n+33])
    for j in range(25):
        ends = [node(0,32,j),node(1,0,j)]
        if j < 12:
            m.add_cbush(2001+j, 101, ends, x=[0.,1.,0.], g0=None, cid=0)
        else:
            m.add_celas1(2001+j, 102, ends, c1=3, c2=3)
    m.add_eigrl(1, nd=12)
    m.write_bdf(str(deck))
    deck.write_text("SOL 103\nCEND\nECHO=NONE\nMETHOD=1\nDISPLACEMENT(PLOT)=ALL\nBEGIN BULK\nPARAM,POST,-1\nPARAM,K6ROT,10.\nPARAM,COUPMASS,-1\n"+deck.read_text()+"\nENDDATA\n")


def solve(exe, deck):

    run_solver(exe, deck)
    op = OP2(debug=False)
    op.read_op2(str(deck.with_suffix(".op2")))
    modes = next(iter(op.eigenvectors.values()))
    assert modes.data.shape == (12,1650,6) and np.isfinite(modes.data).all()
    assert np.all(np.asarray(modes.eigns) > 0)
    f = np.sqrt(modes.eigns)/(2*np.pi)
    print(deck.name, f, flush=True)
    return f


def main():
    p = argparse.ArgumentParser()
    p.add_argument("huan", type=Path)
    p.add_argument("nastran")
    p.add_argument("--out", type=Path, default=Path("temp/HuanHybrid"))
    args = p.parse_args()
    root = args.out.resolve()
    root.mkdir(parents=True, exist_ok=True)
    deck = root/"HuanHybrid.bdf"
    build(args.huan, deck)
    f = solve(args.nastran, deck)
    params = [
        dict(name="BUSHK3", type="K3", target_type="PBUSH", property_id=101,
             initial=200000., lower=50000., upper=500000.),
        dict(name="ELASK", type="K", target_type="PELAS", property_id=102,
             initial=150000., lower=30000., upper=400000.),
    ]
    sens = root/"sensitivity.bdf"
    convert_to_sol200(input_bdf=str(deck), output_bdf=str(sens), parameters=params,
                      responses=[dict(name=f"FREQ{i}", type="FREQ", mode_number=i)
                                 for i in range(1, 13)],
                      settings={"sol200.sensitivity_csv": True})
    run_solver(args.nastran, sens)
    updated = root/"HuanHybrid_updated.bdf"
    _update_bdf_parameter_values(input_bdf=str(deck), output_bdf=str(updated),
                                 parameter_columns=params, updated_parameter_values=[240000.,120000.])
    g = solve(args.nastran, updated)
    with (root/"frequencies.csv").open("w", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(["mode","baseline_Hz","updated_Hz","change_pct"])
        writer.writerows((i,a,b,100*(b/a-1)) for i,(a,b) in enumerate(zip(f,g),1))



if __name__ == "__main__":
    main()

