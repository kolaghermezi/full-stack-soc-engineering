#!/usr/bin/env python3
"""Reset-aware RTL-to-mapped interface equivalence for the subsystem."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tempfile


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def quote(path):
    return '"' + str(path).replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    root = Path(__file__).resolve().parents[3]
    base = root / "reports/integration/stream_crossbar"
    for tool in ("yosys", "sby"):
        if not shutil.which(tool):
            raise SystemExit("Missing tool: " + tool)

    index_path = base / "latest_mapping.json"
    index = json.loads(index_path.read_text())
    if not index["all_six_mapping_jobs_passed"]:
        raise SystemExit("Passing mapping matrix required.")

    mapping = Path(index["results_directory"])
    saved = json.loads((mapping / "summary.json").read_text())
    if not saved["all_six_mapping_jobs_passed"]:
        raise SystemExit("Retained mapping summary is not passing.")
    if saved["jobs"] != index["jobs"]:
        raise SystemExit("Mapping index and retained summary differ.")

    tracked = {}

    def verify(path, digest):
        path = Path(path)
        if not path.is_file() or sha(path) != digest:
            raise SystemExit("Input mismatch: " + str(path))
        tracked[str(path)] = digest

    for name, digest in index["input_hashes"].items():
        verify(root / name, digest)
        verify(mapping / "inputs" / Path(name).name, digest)

    lib = Path(index["liberty"]["path"])
    verify(lib, index["liberty"]["sha256"])

    for row in index["jobs"]:
        folder = mapping / row["case"]
        verify(folder / "mapped.v", row["mapped_verilog_sha256"])
        verify(folder / "mapped.json", row["mapped_json_sha256"])

    run = Path(tempfile.mkdtemp(prefix="equiv_system_", dir=base))
    inputs = run / "inputs"
    inputs.mkdir()
    for name in index["input_hashes"]:
        shutil.copyfile(root / name, inputs / Path(name).name)

    version = subprocess.check_output(["yosys", "-V"], text=True).strip()
    (run / "tool_version.txt").write_text(version + "\n")
    (run / "dependencies.json").write_text(json.dumps({
        "mapping_directory": str(mapping),
        "rtl": index["input_hashes"],
        "liberty": index["liberty"],
        "mapped_jobs": index["jobs"],
    }, indent=2))
    print("Results directory:", run, flush=True)

    def execute(command, cwd, log, timeout):
        with log.open("w") as handle:
            try:
                return subprocess.run(
                    command, cwd=cwd, stdout=handle,
                    stderr=subprocess.STDOUT, timeout=timeout,
                ).returncode
            except subprocess.TimeoutExpired:
                handle.write("\nRUNNER TIMEOUT\n")
                return 124

    rows = []
    for mapped in index["jobs"]:
        name = mapped["case"]
        params = mapped["parameters"]
        ni = params["INPUTS"]
        no = params["OUTPUTS"]
        width = params["DATA_WIDTH"]
        dw = max(1, (no - 1).bit_length())
        job = run / name
        job.mkdir()

        for path in inputs.iterdir():
            shutil.copyfile(path, job / path.name)
        shutil.copyfile(mapping / name / "mapped.v", job / "mapped.v")

        # Prepare independent gold and gate modules without equiv_make cutpoints.
        prep = (
            "read_verilog -sv register_slice.sv "
            "stream_crossbar.sv stream_crossbar_system.sv\n"
            f"chparam -set INPUTS {ni} -set OUTPUTS {no} "
            f"-set DATA_WIDTH {width} stream_crossbar_system\n"
            "hierarchy -check -top stream_crossbar_system\n"
            "proc\n"
            "flatten\n"
            "opt_expr -keepdc\n"
            "opt_clean\n"
            "opt -noff -keepdc\n"
            "delete t:$scopeinfo\n"
            "check -assert\n"
            "rename stream_crossbar_system gold\n"
            "design -stash gold_design\n"
            f"read_liberty -ignore_miss_func {quote(lib)}\n"
            "read_verilog mapped.v\n"
            "hierarchy -check -top stream_crossbar_system\n"
            "proc\n"
            "flatten\n"
            "delete t:$scopeinfo\n"
            "opt\n"
            "check -assert\n"
            "rename stream_crossbar_system gate\n"
            "design -stash gate_design\n"
            "design -copy-from gold_design -as gold gold\n"
            "design -copy-from gate_design -as gate gate\n"
            "write_verilog -noattr models.v\n"
        )
        (job / "prepare.ys").write_text(prep)

        print("Preparing", name, flush=True)
        prep_exit = execute(
            ["yosys", "-l", "prepare.log", "prepare.ys"],
            job, job / "prepare_console.log", 180,
        )

        results = []
        problems = []
        if prep_exit == 0 and (job / "models.v").is_file():
            wrapper = f"""
`default_nettype none
module system_equivalence_formal(input wire clk);
    (* anyseq *) reg rst_n;
    (* anyseq *) reg [{ni-1}:0] in_valid;
    (* anyseq *) reg [{ni*width-1}:0] in_data;
    (* anyseq *) reg [{ni*dw-1}:0] in_dest;
    (* anyseq *) reg [{no-1}:0] out_ready;

    wire [{ni-1}:0] gold_ready, gate_ready;
    wire [{no-1}:0] gold_valid, gate_valid;
    wire [{no*width-1}:0] gold_data, gate_data;

    gold rtl_model(
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(gold_ready),
        .in_data(in_data), .in_dest(in_dest),
        .out_valid(gold_valid), .out_ready(out_ready),
        .out_data(gold_data)
    );
    gate mapped_model(
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(gate_ready),
        .in_data(in_data), .in_dest(in_dest),
        .out_valid(gate_valid), .out_ready(out_ready),
        .out_data(gate_data)
    );

    reg past_valid=0;
    always @(posedge clk) begin
        past_valid <= 1;
        if (!past_valid)
            assume(!rst_n);
        if (past_valid && rst_n) begin
            assert(gold_ready == gate_ready);
            assert(gold_valid == gate_valid);
        end
    end

    genvar o;
    generate
        for (o=0; o<{no}; o=o+1) begin: compare_output
            always @(posedge clk) begin
                if (past_valid && rst_n && gold_valid[o])
                    assert(gold_data[o*{width} +: {width}] ==
                           gate_data[o*{width} +: {width}]);
                cover(past_valid && rst_n &&
                      gold_valid[o] && gate_valid[o] && out_ready[o]);
            end
        end
    endgenerate
endmodule
`default_nettype wire
"""
            (job / "wrapper.sv").write_text(wrapper)

            for mode in ("prove", "cover"):
                engine = (
                    "abc pdr" if mode == "prove"
                    else "smtbmc --unroll z3"
                )
                lowering = (
                    "techmap\nopt -fast\nsetundef -anyseq\nopt_clean\n"
                    if mode == "prove" else ""
                )
                config = (
                    "[options]\n"
                    f"mode {mode}\n"
                    "depth 12\n"
                    "timeout 180\n\n"
                    "[engines]\n"
                    f"{engine}\n\n"
                    "[script]\n"
                    "read -formal -sv models.v wrapper.sv\n"
                    "prep -top system_equivalence_formal -flatten\n"
                    "async2sync\n"
                    "chformal -assert -lower\n"
                    "opt_clean\n"
                    + lowering +
                    f"select -assert-count {no+2} t:$assert\n"
                    "select -clear\n"
                    "write_json ../prepared.json\n\n"
                    "[files]\n"
                    + str(job / "models.v") + "\n"
                    + str(job / "wrapper.sv") + "\n"
                )
                config_path = job / (mode + ".sby")
                config_path.write_text(config)
                work = job / mode
                print("Running", mode, name, flush=True)
                code = execute(
                    ["sby", "-d", str(work), str(config_path)],
                    job, job / (mode + "_console.log"), 210,
                )

                status_file = work / "status"
                status = (
                    status_file.read_text().strip()
                    if status_file.is_file() else "MISSING"
                )
                assertions = 0
                prepared = work / "prepared.json"
                if prepared.is_file():
                    design = json.loads(prepared.read_text())
                    assertions = sum(
                        cell["type"] == "$assert"
                        for module in design["modules"].values()
                        for cell in module.get("cells", {}).values()
                    )
                traces = len(list(work.glob("engine_*/trace*.vcd")))
                passed = (
                    code == 0 and status.split()[0] == "PASS"
                    and assertions == no+2
                    and (mode != "cover" or traces > 0)
                )
                result = dict(
                    mode=mode, engine=engine, exit=code, status=status,
                    assertion_cells=assertions, cover_traces=traces,
                    passed=passed,
                )
                results.append(result)
                print(json.dumps(result), flush=True)
                if not passed:
                    print("\n".join(
                        (job / (mode + "_console.log")).read_text(
                            errors="replace"
                        ).splitlines()[-40:]
                    ))
                    break
        else:
            problems.append("Model preparation failed.")
            print("\n".join(
                (job / "prepare_console.log").read_text(
                    errors="replace"
                ).splitlines()[-40:]
            ))

        local_changed = [
            name for name, digest in index["input_hashes"].items()
            if sha(job / Path(name).name) != digest
        ]
        if sha(job / "mapped.v") != mapped["mapped_verilog_sha256"]:
            local_changed.append("mapped.v")

        passed = (
            prep_exit == 0 and len(results) == 2
            and all(result["passed"] for result in results)
            and not problems and not local_changed
        )
        row = dict(
            case=name, preparation_exit=prep_exit,
            jobs=results, problems=problems,
            changed_snapshots=local_changed,
            mapped_verilog_sha256=mapped["mapped_verilog_sha256"],
            passed=passed,
        )
        rows.append(row)
        (job / "summary.json").write_text(json.dumps(row, indent=2))
        if not passed:
            break

    changed = [
        path for path, digest in tracked.items()
        if sha(Path(path)) != digest
    ]
    complete = (
        len(rows) == 6 and all(row["passed"] for row in rows)
        and not changed
    )
    summary = {
        "scope": "Reset-aware RTL-to-mapped interface equivalence",
        "reset_contract": "Initial sampled active-low reset",
        "comparison": (
            "Ready and valid always outside reset; "
            "payload whenever corresponding output valid is asserted"
        ),
        "environment_assumptions": [
            "Reset asserted on the initial sampled clock edge"
        ],
        "tool": version,
        "input_hashes": index["input_hashes"],
        "liberty": index["liberty"],
        "jobs": rows,
        "changed_inputs": changed,
        "all_six_interface_equivalence_jobs_passed": complete,
        "system_timing_verified": False,
        "physical_signoff": False,
    }
    (run / "summary.json").write_text(json.dumps(summary, indent=2))
    if complete:
        record = (
            root / "docs/integration/"
            "stream_crossbar_system_equivalence_validation.json"
        )
        record.write_text(json.dumps(summary, indent=2) + "\n")
        print("Commit-ready validation record:", record)

    print("All six interface equivalence jobs passed:", complete)
    print("Results directory:", run)
    return 0 if complete else 1


if __name__ == "__main__":
    raise SystemExit(main())
