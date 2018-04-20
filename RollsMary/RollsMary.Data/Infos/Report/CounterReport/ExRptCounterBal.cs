using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report.CounterReport {

    /// <summary>
    /// 39.轉碼-->櫃數表-->列印
    ///   Export39AtRptCounterBal
    /// </summary>
    public class ExRptCounterBal : BaseExcelReport, IExcelReport {

        public ExRptCounterBal(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pShift"] is string) pShift = __valCollect["pShift"].ToString();
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pDate);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            //*wcf start
            //AtRptCounterBal rpt_cb = new AtRptCounterBal();
            ReportInfo _info = new ReportInfo();
            string _groupByCardCode = "N";
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();

            GetCounterBalResult _bal = _info.GetCounterBal("GET", pCompNo, bCageCodeIn, pDate.ToString(ConstantString.STR_DATE), pShift, "", "", 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, pLineGrp).OrderBy(x => x.rLineGrp).SingleOrDefault();
            List<GetCounterRollInfoResult> _RollDataLst = _info.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp, _groupByCardCode).OrderBy(x => x.rLineGrp).ToList();
            var query = from r in _RollDataLst
                        group r by new { r.rLineGrp, r.rAgentCode, r.rCName, r.rEName }
                            into grp
                            select new {
                                grp.Key.rLineGrp,
                                grp.Key.rAgentCode,
                                rLastRollTime = grp.Max(r => r.rLastRollTime),
                                grp.Key.rCName,
                                grp.Key.rEName,
                                rSumRollTot = grp.Sum(r => r.rSumRollTot)
                            };

            string _Path = __currDirectory + "ExcelTemplate\\AtRptCounterBalTemp.xlsx"; //Server.MapPath("~/ExcelTemplate/AtRptCounterBalTemp.xlsx");
            __excel.LoadXlsx(_Path, XlsxOptions.None);
            ExcelWorksheet _sheet = __excel.Worksheets[0];
            //櫃數表
            _sheet.Cells["A1"].Value = __compGroupName + Lang.eCounterBal;
            _sheet.Cells["B2"].Value = pCompanies;
            _sheet.Cells["B3"].Value = pShift;
            _sheet.Cells["B4"].Value = pDate;
            _sheet.Cells["B5"].Value = pLineGrp;

            _sheet.Cells["E2"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            _sheet.Cells["E3"].Value += __compMainName;

            _sheet.Cells["C6"].Value = _bal.rNNChip_BF;
            _sheet.Cells["C7"].Value = _bal.rNNChipMth_BF;
            _sheet.Cells["C8"].Value = _bal.rNNChip_Buy;
            _sheet.Cells["C9"].Value = _bal.rCompCapital_Lend;
            _sheet.Cells["C10"].Value = _bal.rStoreChip_Lend;
            _sheet.Cells["C11"].Value = _bal.rNNChip_Cur;
            _sheet.Cells["C12"].Value = _bal.rCChip_Cur;
            _sheet.Cells["C13"].Value = _bal.rCash;
            _sheet.Cells["C14"].Value = _bal.rCounterBalAmt;
            _sheet.Cells["C15"].Value = _bal.rRollingBalAmt;

            _sheet.Cells["E6"].Value = _bal.rCompCapital;
            _sheet.Cells["E7"].Value = _bal.rMthBuyChipTot;
            _sheet.Cells["E8"].Value = _bal.rIOU;
            _sheet.Cells["E9"].Value = _bal.rCheque;
            _sheet.Cells["E10"].Value = _bal.rMthRollingTot;
            _sheet.Cells["E11"].Value = _bal.rRollingDaily;
            _sheet.Cells["E12"].Value = _bal.rRollingShift;
            _sheet.Cells["E13"].Value = _bal.rCounterBalNoIOU;
            _sheet.Cells["E14"].Value = _bal.rCanUsedCompCapital;

            int _startColumn = 0;
            int _startRow = 17;
            int _endRow = _startRow;
            CellStyle timeFormat = new CellStyle();
            timeFormat.NumberFormat = ConstantString.STR_DATETIME;
            //CellStyle numFormat = new CellStyle();
            //numFormat.NumberFormat = "###,##0.00;(###,##0.00)";
            List<string> lineGrpLst = _RollDataLst.OrderBy(x => x.rLineGrp).Select(x => x.rLineGrp).Distinct().ToList();

            foreach (var lineGrp in lineGrpLst) {
                _sheet.Cells[_startRow, _startColumn].Value = lineGrp;
                DataTable dt = new DataTable();
                dt.Columns.Add(Lang.txtStaffNo, typeof(string));
                dt.Columns.Add(Lang.txtLastRollingTime, typeof(DateTime));
                dt.Columns.Add("CName", typeof(string));
                dt.Columns.Add("EName", typeof(string));
                dt.Columns.Add(Lang.txtRollingTotal, typeof(decimal)); ;
                foreach (var item in query.Where(x => x.rLineGrp == lineGrp).OrderBy(x => x.rAgentCode)) {
                    dt.Rows.Add(item.rAgentCode, item.rLastRollTime, item.rCName, item.rEName, item.rSumRollTot);
                }

                _sheet.InsertDataTable(dt, _startRow + 1, _startColumn + 1, false);
                _endRow = _startRow + dt.Rows.Count + 1;

                CellRange crr = _sheet.Rows[_endRow].Cells;
                crr["F"].Formula = String.Format("=SUM(F{0}:F{1})", _startRow + 2, _endRow);
                _sheet.Cells.GetSubrangeAbsolute(_startRow, _startColumn, _endRow, _startColumn).Merged = true;
                _sheet.Cells.GetSubrangeAbsolute(_startRow, _startColumn, _endRow, _startColumn).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                _sheet.Cells.GetSubrangeAbsolute(_startRow + 1, _startColumn + 1, _endRow, _startColumn + 1).Style = timeFormat;
                _startRow = _endRow + 1;
            }
            if (lineGrpLst.Count == 0) {
                _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            return ExportExcelStream(__excel);
        }
    }
}