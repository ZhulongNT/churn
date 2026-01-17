# Copilot Instructions for AI Agents

## 项目架构与目标
- 信用卡客户细分与流失预测，分为数据预处理、客户细分（无监督）、流失预测（监督）、细分增强预测和模型解释。
- 主数据文件为 `data/BankChurners.csv`，已去除朴素贝叶斯相关列，目标变量为 `Attrition_Flag`。
- 代码和脚本分布于 `scripts/`、根目录下的 `download.sh`、`install-script.sh`、`Dockerfile`。

## 关键开发流程
- 数据初始化：运行 `scripts/00-init-dataset.sh`，自动下载数据并裁剪无关列。需预装 `kaggle`。
- 环境搭建：通过 `Dockerfile` 构建，包含 Python 3.13、常用工具、code-server。依赖建议在 Docker 构建阶段安装。
- 数据处理与建模：分为数据清洗、特征工程、聚类（KMeans/GMM/自编码器）、分类（逻辑回归/随机森林/XGBoost），结合 SMOTE、类别权重等方法处理类别不平衡。
- 模型评估与解释：聚类用轮廓系数、PCA/UMAP可视化，分类用召回率、F1、ROC-AUC，解释采用特征重要性和 SHAP。

## 项目约定与特殊模式
- 数据文件约定：所有数据均存放于 `data/`，主数据文件为 `BankChurners.csv`，脚本自动处理格式和列数。
- 脚本参数与环境变量：如 `install-script.sh` 需传入 `<tag:sha>` 参数，部分脚本依赖环境变量（如 `RANDOM_SEED`）。
- 依赖管理：`download.sh` 检查 `jq`、`curl`、`wget`，缺失时直接报错并建议在 Dockerfile 预装。
- 目录结构：初始化和数据处理脚本在 `scripts/`，数据在 `data/`，配置和安装相关在根目录。

## 典型命令示例
- 初始化数据集：`bash scripts/00-init-dataset.sh`
- 构建环境：`docker build -t churn-predict .`
- 运行容器：`docker run -it churn-predict`
- 下载 VSCode 相关资源：`bash download.sh`
- 安装服务器端：`bash install-script.sh <tag:sha>`

## 参考文件
- 业务流程与方法论详见 [README.md](README.md)
- 数据处理与初始化脚本见 [scripts/00-init-dataset.sh](scripts/00-init-dataset.sh)
- 环境与依赖配置见 [Dockerfile](Dockerfile)、[download.sh](download.sh)、[install-script.sh](install-script.sh)

---

# 项目最佳实践（Opinionated）

## 1️⃣ 项目结构与流程
- 分离无监督（细分）与监督（流失预测）任务，避免混用。
- 多 notebook/script，保持原始数据不可变。
- 不要在同一步混用聚类和流失标签。

## 2️⃣ 数据处理与泄漏
- 立即删除 Naive Bayes 列。
- 先 train/test split，再做 SMOTE/缩放/编码。
- 仅用训练集 fit scaler/encoder。
- 不要对全量数据做 SMOTE/缩放。
- 聚类时不使用流失标签。

## 3️⃣ 特征工程
- 优先用金融相关比率（如信用利用率、活跃度、均值等），并说明原因。
- 聚类特征需归一化。
- 不要用未来信息或客户ID。

## 4️⃣ 客户细分（聚类）
- 多算法对比，合理选 k 并解释。
- 聚类后做群体画像。
- PCA/UMAP 仅用于可视化。
- 不要假定聚类有“真相”。

## 5️⃣ 流失预测
- 先用简单模型（逻辑回归），核心指标为 ROC-AUC/Recall。
- 明确处理类别不平衡。
- 不优化 accuracy，不用默认 0.5 阈值。

## 6️⃣ 不平衡处理
- 仅对训练集做 SMOTE/权重/采样，测试集保持原样。
- 不要多重采样或平衡测试集。

## 7️⃣ 细分+预测集成
- 聚类标签可作为特征，比较有无细分效果。
- 分析各群体流失率。
- 不强行集成无效细分。

## 8️⃣ 可解释性
- 用特征重要性/SHAP，解释业务含义。
- 不要只贴图不解读。

## 9️⃣ 评估与报告
- 站在银行经理视角，输出可行动客户名单。
- 展示指标 trade-off，解释业务影响。

## 🔟 可复现性
- 固定随机种子，使用 pipeline，保存模型与配置。
- 不混用 EDA 与训练代码。

## 常见错误
- 用流失标签做聚类（泄漏）
- 优化 accuracy（误导）
- 无业务解释（金融场景必需）
- 不处理不平衡（模型无用）
- 过度吹嘘深度学习（不加分）

## 提交前自查
- 结果可被银行实际应用？
- 每个特征/指标都能解释？
- 流程教授能信任？

---

如有不清楚或需补充之处，请反馈以便完善。