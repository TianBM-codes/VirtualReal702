# sensitivity run_and_store 接口逻辑速查

> 文件对应源码：`services/model_update/analysis/sensitivity_service.py`
> 路由入口：`webapi/routers/sensitivity.py` → `POST /sensitivity/abaqus/run_and_store`
> 兼容旧路径：`POST /sensitivity/run_and_store`

## 维护约定（2026-12-06）

- 系统配置统一读取程序根目录的 `service_config.json`，由 `config.py` 负责读取；L3 和后台 runner 共用这个读取入口。启动目录、`CONFIG_FILE` 和同名环境变量不再覆盖配置。配置文件错误时直接报告错误，不再悄悄使用另一份配置。
- Abaqus 使用 `APP_ABAQUS_CMD`，Nastran 使用 `NASTRAN`，灵敏度转换脚本的 Python 使用 `APP_PYTHON_CMD`（空值表示服务当前的 Python）。这些路径由服务端配置，Web 请求不再定义 `abaqus`、`python3`、`nastran` 字段。旧请求中这些额外字段按请求模型默认规则忽略。修改配置后重启 Web 服务及独立 runner。
- 三个灵敏度工作流共用 `_sensitivity_workflow_kwargs`：普通业务字段直接转发，只在这里处理 `input_inp_name`、输出目录及 `async_submit`。生成入口允许不传 INP，其他两个入口仍要求输入文件。
- 模型修正的每次 Abaqus 迭代调用 `solver_service.run_abaqus_job`，复用输入检查、命令生成、求解前清理及进程执行；修正服务只负责后续结果解析和迭代处理。
- 贝叶斯公式、散布校验、文本矩阵读取和 INP 参数回写统一在 `bayesian_math_service.py` 维护；`bayesian_service.py` 只导入并继续暴露原有函数名。保留主流程当前采用的残差公式 `(r_model - r_target) / abs(r_model)`，不再存在导入后又被同名函数覆盖的两套实现。
- 参数曲线和响应曲线共用 `_get_stored_sensitivity_curves`，只在响应曲线中转置矩阵；表格直接按参数列读取，不再先构造整份转置矩阵。
- 已保存的独立工具、历史实现和未调用文件均保留。内部函数的可选执行器参数仍保留供现有脚本调用，不作为 Web 请求参数。

---

## 耗时日志排查（2026-12-06）

日志自动开启，使用注册表中该项目的真实工作区路径，不随求解输出目录改变：

```text
<真实项目目录>/logs/<工作类型>/<时间戳_唯一编号>/analysis.log
```

工作类型包括 `model_parse`（模型解析）、`result_parse`（结果组解析）、`model_preprocess` / `model_precompute`（预处理和显示缓存准备）、`model_catalog` / `model_update_import`（修正数据导入）、`sensitivity`（灵敏度）、`bayesian`（模型修正）、`solver`（独立求解）。同一次流程的嵌套调用写入同一份日志；独立后台任务会在同一项目的 `logs` 下另建记录。

- `[stage_start]`：阶段名称 `operation`、开始时间 `started_at`、相关文件、结果组或迭代序号。子进程阶段还记录 `label` 和执行命令。
- `[stage_complete]` / `[stage_failed]`：开始和结束时间、`elapsed_seconds`（秒）；失败时记录错误类型、错误说明或子进程返回码，异常堆栈保留在同一日志中。
- `stage_id` / `parent_stage_id` 用于对应父子步骤。父阶段耗时包含子阶段，不应把两者直接相加。
- 求解器的完整标准输出和标准错误文件也在该次日志目录下，`solver_start` 中记录其路径。
- 每条记录立即写入文件，运行中可以查看。若最后只有某阶段的 `stage_start`，说明该阶段尚未结束，或进程被外部终止；该情况下无法记录正常的结束耗时。
- 返回字典的顶层工作流会附带 `analysis_log_path`。没有项目编号的独立工具使用其输出目录；没有输出目录则写入当前目录的 `analysis_logs`，不把日志放入将被重建的临时解析工作区。

建议先看最后一个尚未完成的阶段，或者比较各个 `[stage_complete]` 的 `elapsed_seconds`，再查看对应子步骤或求解器输出。更新程序后需重启服务及独立 runner；无需修改 `service_config.json`。

## 一、三个公开入口函数

| 函数 | 路由 | 说明 |
|---|---|---|
| `run_sensitivity_inp_and_store` | `POST /sensitivity/abaqus/run_and_store` | 主入口：跑 Abaqus、解析结果、入库、（可选）合并场 |
| `generate_sensitivity_inp_and_store` | `POST /sensitivity/abaqus/generate_run_and_store` | 先从 DB 生成 INP，再调用 `run_sensitivity_inp_and_store` |
| `store_dsa_sensitivity_results` | `POST /sensitivity/abaqus/calculate_and_store` | 另一条路：支持传已有 ODB/workspace，直接解析入库（无 merge） |

`generate_sensitivity_inp_and_store` 透传所有参数给 `run_sensitivity_inp_and_store`，只多了 INP 生成一步，行为完全一致。

补充：

- `POST /sensitivity/abaqus/generate_run_and_store` 现在支持极简请求。
- 当项目里已经定义好正式参数和正式响应后，`step / instances / response_component / position` 可以不显式传入，由后端在结果解析阶段自动补全。
- 项目内源 `inp` 建议通过 `input_inp_name` 传文件名或相对路径。

---

## 二、`run_sensitivity_inp_and_store` 完整流程

```
输入 INP + output_dir
        │
        ▼
 ① run_abaqus_job()          ← 跑 Abaqus 求解，得到 ODB
        │
        ├─ parse_via_project_results=True (默认)
        │         │
        │         ▼
        │  ② _submit_project_result_group_and_wait()
        │     • 调 L3 API 把 ODB 注册为 project result_group
        │     • 轮询直到 status="ready"
        │     • 返回 workspace = settings.data_root/<project_id>
        │              source_result_group = "sensitivity_batch_<batch>_<job>_<ts>"
        │
        └─ parse_via_project_results=False
                  │
                  ▼
           ③ 在本地 build_workspace_from_odb()
              workspace = output_dir/<job_name>_workspace   ← 本地临时目录
              source_result_group = None
        │
        ▼
 ④ _load_dsa_normalized_sensitivity_matrix()
     • 从 workspace 读取 d_U_T1…TN 字段
     • 计算归一化灵敏度矩阵
     • 返回 matrix_payload，含 "workspace" 键
        │
        ▼
 ⑤ _finalize_sensitivity_store_result()
     • 把矩阵写进 MySQL（project 灵敏度表）
     • 组装 result dict，其中：
         result["workspace"] = matrix_payload["workspace"]
         result["step"]      = matrix_payload["step"]
        │
        ▼
 ⑥ merge_fields=True ?
     ├─ parse_via_project_results=True
     │     ▼
     │  merge_dsa_sensitivity_fields(
     │      workspace = result["workspace"],         ← L3 项目 workspace
     │      source_result_group = <project RG>,      ← 步骤②里的 RG 名
     │      result_group = resolved_merge_result_group
     │  )
     │  写出字段 d_<node>_<comp>_T 到项目 workspace
     │
     └─ parse_via_project_results=False
           当前行为：merge 写入本地 solver workspace（路径不对！）
           原因：result["workspace"] = output_dir/<job>_workspace
           ⚠ 计划修复：False 时跳过 merge，让调用方另行触发
        │
        ▼
 返回 result dict
```

---

## 三、关键参数语义

### workspace 路径决策

| 场景 | resolved_workspace |
|---|---|
| `parse_via_project_results=True` | `settings.data_root/<project_id>`（L3 项目目录） |
| `parse_via_project_results=False` | `output_dir/<job_name>_workspace`（本地临时目录） |

`settings.data_root` 来自 `src/l3/core/config.py`，优先级：环境变量 `APP_DATA_ROOT` > `service_config.json` > 默认 `<repo_root>/model`。

### workspace_frame（帧号重映射）

| 场景 | workspace 内帧索引 |
|---|---|
| `parse_via_project_results=True` | 固定 `0`（L3 只提取了请求帧，存为 frame_idx=0） |
| `parse_via_project_results=False` | 用户传入的 `frame` 原值 |

实现：`_resolved_workspace_frame()` at line ~1278。

### result_group 命名规则

| 名称 | 格式 | 用途 |
|---|---|---|
| `source_result_group` | `sensitivity_batch_<batch>_<job>_<ts>` | L3 存原始 d_U_T* 字段的 RG |
| `resolved_merge_result_group` | `sensitivity_<batch>_<response_token>` | merge 后写出的 RG，前端下拉用这个 |

`resolved_merge_result_group` 由 `_auto_merge_result_group(batch_no, field_prefix)` 生成，或由请求体 `merge_result_group` 覆盖。

`_auto_merge_result_group` 实现（line ~1230）：
```python
response_field = _field_prefix_response_token(field_prefix) or "sensitivity"
# field_prefix="d_U_T" → response_field="U"
raw = f"sensitivity_{batch_no}_{response_field}"   # e.g. "sensitivity_1_U"
return _normalize_result_group_name(raw)
```

### cleanup_process_files

`True`（默认）时，Abaqus 生成的过程文件（`.msg`, `.dat`, `.sta` 等）在解析完后删除。**不删 workspace 和 ODB。**

---

## 四、merge_dsa_sensitivity_fields 做了什么

入口：`sensitivity_service.py` line ~4217，调用 `dsa_merge_service.merge_dsa_fields()`。

```
从 MySQL 加载 project 优化参数（set_name, element_label 等）
        │
        ▼
从 workspace manifest.db 找所有 d_U_T* 字段（按 source_result_group 过滤）
        │
        ▼
读每个字段每个 instance 的 labels + data（H5 文件）
        │
        ▼
按 (响应节点 label, 分量) 生成合并场名：d_<node>_<comp>_T
        │
        ▼
写回 workspace（ExternalResultWriter），result_group = resolved_merge_result_group
```

合并后的字段格式示例：`d_4_U1_T`（节点 4 在 U1 方向的灵敏度场）。

---

## 五、已知问题

### merge 写入路径错误（parse_via_project_results=False）

- **现象**：merge 结果写进 `output_dir/<job>_workspace`，L3 无法从项目 workspace 提供该场。
- **根因**：`merge_dsa_fields` 用同一个 `workspace` 既读源字段又写结果；`False` 时该 workspace 是本地 solver 目录，不是 L3 项目目录（`settings.data_root/<project_id>`）。
- **临时方案（方案 B）**：`parse_via_project_results=False` 时跳过 merge，响应体返回 `merge_skipped_reason`，调用方需在 ODB 导入 L3 后再手动调 `POST /sensitivity/merge_fields`。
- **彻底修复（方案 A）**：给 `merge_dsa_fields` 加 `source_workspace` 参数，读写分离。

---

## 六、`store_dsa_sensitivity_results` 的区别

- 接受已有 `workspace` 或 `odb_path`（不一定重新跑 Abaqus）。
- `odb_path` 存在时，在 `build_dsa_normalized_sensitivity_matrix` 内部自动建 workspace（路径：`workspace_root/<odb_stem>_workspace`，`workspace_root` 对应 `output_dir`）。
- **没有** `merge_fields` 参数，不触发合并。需要合并另调 `POST /sensitivity/merge_fields`。

---

## 七、`POST /sensitivity/merge_fields` 独立端点

调用 `merge_dsa_sensitivity_fields(project_id, workspace, step, frame, field_prefix, ...)`。

**前提**：`workspace` 里必须已有目标 d_U_T* 字段（source_result_group 对应的数据已入库）。

典型用法（配合 `parse_via_project_results=False` 的 run_and_store）：
1. `run_and_store` 跑完，ODB 在 output_dir。
2. 手动调 `workspace/build`（或 L3 project result_group 接口）把 ODB 导入项目 workspace。
3. 调 `merge_fields`，传项目 workspace 路径和正确的 `source_result_group`。

---

## 八、instance_name=NULL 导致 merge_fields crash 的根因分析

### Bug 现象

`merge_fields` 最后一步报错：
```
FileNotFoundError: Geometry HDF5 not found: \\l1\\geometry\\.h5
```
路径中实例名缺失（`.h5` 前面为空）。

### 数据链路（PART-1 / PART-1-1 标准 INP）

| 层级 | instance_name | part_name |
|------|--------------|-----------|
| INP parser：PART scope elset | None（设计如此） | "PART-1" |
| `t_mt_py_fem_quantity_set_capability` | NULL | "PART-1" |
| `t_mt_py_fem_selected_parameter`（LOCAL 模式）| NULL | "PART-1" |
| manifest.db `instances` | "PART-1-1" | "PART-1" |
| manifest.db `element_sets` | "PART-1-1" | — |

**PART scope elset 的 `instance_name=NULL` 是正常的**：INP 的 `*Elset` 定义在 `*Part` 块里，天生不绑定实例，只有 `part_name`。实例名需要通过 `part_name` 反查 manifest 得到。

### 根因

`dsa_merge_service._resolve_element_labels` 的 `element_label` 分支：

```python
# 旧代码
instance_name = param_row.get("instance_name") or ""   # NULL → ""
result[instance_name] = [int(element_label)]            # result[""] = [...]
```

空字符串 key 最终传到 `write_element(instance="")` → 路径 `\\l1\\geometry\\.h5` → crash。

### 修复（提交 `fc8ae7d`）

`instance_name` 为空时，用 `part_name` 查 manifest：

```python
if instance_name:
    result[instance_name] = [int(element_label)]
    return result
# instance_name 为空：用 part_name 展开实例
if part_name:
    for inst in repo.get_instances_by_part_name(part_name):
        result[str(inst)] = [int(element_label)]
else:
    for inst_row in repo.list_instances():
        result[str(inst_row["instance_name"])] = [int(element_label)]
return result
```

### 为什么解析侧不需要改

- `src/inp/parser.py`：正确解析 `part=PART-1` → `Instance.part_name="PART-1"` ✅
- `src/inp/exporter.py`：写 manifest `instances` 表时 `part_name="PART-1"` ✅
- `src/l1/abaqus_dump.py`：读 ODB `instance.partName` → `"PART-1"` ✅
- `get_instances_by_part_name("PART-1")` → `["PART-1-1"]` ✅

整条解析链路正确，唯一 bug 在 `_resolve_element_labels` 未利用已有的 `part_name`。


## 持久化分析日志

灵敏度执行/入库与模型修正工作流每次运行都会新建
`<output_dir>/logs/<时间戳>_<唯一标识>/analysis.log`，不覆盖历史运行。
未指定输出目录时，工程任务分别保存到工程工作目录的
`cal/sensitivity/logs/` 和 `cal/bayesian/logs/`；无工程的文本修正入口
保存到当前目录的 `analysis_logs/bayesian/logs/`。
日志不随临时迭代目录或求解中间文件清理而删除。

`analysis.log` 包含操作名称、输入路径、解析选项、阶段、耗时、迭代事件和异常堆栈；
正常返回的响应新增 `analysis_log_path`。嵌套任务复用外层运行日志，并发任务相互隔离。
外部求解器完整输出实时保存在同一运行目录的 `*.stdout.log` 和 `*.stderr.log`，
对应路径同时写入阶段日志与求解结果。独立求解入口的输出保存到求解工作目录 `logs/`。
ODB 解析子进程输出追加到分析日志，节点灵敏度提取还记录打开 ODB、选定步/帧、
字段数量及逐字段/实例提取进度。每条阶段日志写完即关闭文件，服务重启后仍可读取已写内容。
强制退出时可能没有完成标记；外部求解器自身尚未刷新的输出无法保证保留。

排查时先提供该次运行的 `analysis.log`；若停留在求解阶段，再提供对应的
`*.stdout.log`、`*.stderr.log` 和 Abaqus 自身的 `.sta`/`.msg` 文件。
这些日志仅记录部署更新之后的新运行，不能恢复先前丢失的终端输出。
