# Office / PDF 文档账本

> 从 `.docx` / `.xlsx` / `.pdf` **抽出纯文本**，供搜索。  
> 不修改原 Office 文件。

## 规模

见 `原始/Office/Office统计.txt`（全量后约）：

| 类型 | 数量 | 状态 |
|------|------|------|
| DOCX | 270 | 全部抽出 → `原始/Office/Word文本/` |
| XLSX | 475 | 474 抽出（每表最多约 3000 非空单元格）→ `Excel文本/` |
| PDF | 5 | 全部 `pdftotext` → `PDF文本/` |
| 旧 `.doc` | 60 | **仅清单**，未解析 → `legacy-doc-not-extracted.txt` |

## 关键文件

| 文件 | 用途 |
|------|------|
| [原始/Office/inventory.txt](./原始/Office/inventory.txt) | 全部 Office 路径清单 |
| [原始/Office/关键词命中.txt](./原始/Office/关键词命中.txt) | 登录/配置/OP#/Task 等关键词命中 |
| [原始/Office/中文命中.txt](./原始/Office/中文命中.txt) | 中文行汇总（有上限截断） |
| [原始/Office/extract-errors.txt](./原始/Office/extract-errors.txt) | 失败记录 |
| `Word文本/*.txt` | 每个 Word 一份文本 |
| `Excel文本/*.txt` | 每个 Excel 一份文本 |

## 怎么用

```bash
rg -n "登录|Login|配置|OP#" docs/注释账本/原始/Office/关键词命中.txt
rg -n "Module|规格|需求" docs/注释账本/原始/Office/中文命中.txt | head
# 打开某一份抽出的 Word
less docs/注释账本/原始/Office/Word文本/RollsMary__Module\ Spec__*.txt
```

## 再抽取

```bash
./采集Office.sh
```

## 限制（诚实）

- 旧 `.doc`（非 docx）未自动解析，需转 docx 或人工  
- Excel 超大表只取前 N 个非空单元格，防爆盘  
- 格式/图片/页眉页脚可能丢失，**以原文 Office 为准**  
