using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 40. 轉碼-->櫃數表-->三更結算表
    ///  Export40AtPrtCounterBalSettle
    /// </summary>
    public class ExRptCounterBalAllSettle : BaseExcelReport, IExcelReport {

        public ExRptCounterBalAllSettle(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pDate);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIsAllLine"] is string) pIsAllLine = __valCollect["pIsAllLine"].ToString();
            if (__valCollect["pIsViewAll"] is string) pIsViewAll = __valCollect["pIsViewAll"].ToString();
            //*wcf start
            ReportInfo _info = new ReportInfo();
            //pCompaniesStr = _info.GetRptFnCompaniesStr("", "", pCompanies);
            //pCompaniesStr = GetCompanyName("", "", pCompanies);
            pCompaniesStr = _info.GetRptFnCagesStr("", "", pCages);

            GetRptCounterBalResult _settle = _info.GetRptCounterBal(pCompanies, pCages, pDate, pLineGrp, pIsAllLine, pIsViewAll).SingleOrDefault();
            List<GetRptCounterBalRollInfoResult> _rptCounterBalSettleRollInfo = _info.GetRptCounterBalRollInfo(pCompanies, pCages, pDate, pLineGrp, pIsAllLine, pIsViewAll).OrderBy(x => x.rAgentCode).ToList();

            string _Path = __currDirectory + "ExcelTemplate\\AtRptCounterBalSettleTemp.xlsx"; //Server.MapPath("~/ExcelTemplate/AtRptCounterBalSettleTemp.xlsx");
            __excel.LoadXlsx(_Path, XlsxOptions.None);
            ExcelWorksheet _sheet = __excel.Worksheets[0];
            //三更結算表
            _sheet.Cells["A1"].Value = __compGroupName + Lang.typeCOUNTERSETTLE_Report;
            _sheet.Cells["B2"].Value = pLineGrp;
            _sheet.Cells["B3"].Value = pDate;
            _sheet.Cells["B4"].Value = pCompaniesStr;

            _sheet.Cells["E2"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            _sheet.Cells["F3"].Value += __compMainName;

            _sheet.Cells["C5"].Value = _settle.rNNChip_BF;
            _sheet.Cells["C6"].Value = _settle.rNNChip_Buy;
            _sheet.Cells["C7"].Value = _settle.rCompCapital_Lend;
            _sheet.Cells["C8"].Value = _settle.rStoreChip_Lend;
            _sheet.Cells["C9"].Value = _settle.rNNChip_Cur;
            _sheet.Cells["C10"].Value = _settle.rRollingDaily;
            _sheet.Cells["C11"].Value = _settle.rCChip_Cur;
            _sheet.Cells["C12"].Value = _settle.rCounterBalAmt;
            _sheet.Cells["C13"].Value = _settle.rRollingBalAmt;

            _sheet.Cells["F5"].Value = _settle.rCompCapital;
            _sheet.Cells["F6"].Value = _settle.rMthBuyChipTot;
            _sheet.Cells["F8"].Value = _settle.rIOU;
            _sheet.Cells["F9"].Value = _settle.rCheque;
            _sheet.Cells["F10"].Value = _settle.rBefMthChipStore;
            _sheet.Cells["F11"].Value = _settle.rMthRollingTot;
            _sheet.Cells["F12"].Value = _settle.rCounterBalNoIOU;
            _sheet.Cells["F13"].Value = _settle.rCanUsedCompCapital;

            int _startColumn = 0;
            int _startRow = 15;
            int _endRow = _startRow;
            //CellStyle timeFormat = new CellStyle();
            //timeFormat.NumberFormat = "yyyy-MM-dd HH:mm:ss";
            DataTable dt = new DataTable();
            dt.Columns.Add(DbLang.wAgentCode, typeof(string));
            dt.Columns.Add(Lang.global_txtName, typeof(string));
            dt.Columns.Add(Lang.type_Shift1, typeof(decimal));
            dt.Columns.Add(Lang.type_Shift2, typeof(decimal));
            dt.Columns.Add(Lang.type_Shift3, typeof(decimal));
            dt.Columns.Add(Lang.txtRollingDaily, typeof(decimal));
            dt.Columns.Add(Lang.txtMthRollingBal, typeof(decimal));
            foreach (var item in _rptCounterBalSettleRollInfo) {
                dt.Rows.Add(item.rAgentCode, item.rAgentCName, item.rShift1RollAmt, item.rShift2RollAmt, item.rShift3RollAmt, item.rRollTodayAmt, item.rRollTotAmt);
            }
            _sheet.InsertDataTable(dt, _startRow, _startColumn, false);
            _endRow = _startRow + dt.Rows.Count;
            CellRange crr = _sheet.Rows[_endRow].Cells;
            crr["C"].Formula = String.Format("=SUM(C{0}:C{1})", _startRow + 1, _endRow);
            crr["D"].Formula = String.Format("=SUM(D{0}:D{1})", _startRow + 1, _endRow);
            crr["E"].Formula = String.Format("=SUM(E{0}:E{1})", _startRow + 1, _endRow);
            crr["F"].Formula = String.Format("=SUM(F{0}:F{1})", _startRow + 1, _endRow);
            crr["G"].Formula = String.Format("=SUM(G{0}:G{1})", _startRow + 1, _endRow);
            //_sheet.Cells.GetSubrangeAbsolute(_startRow, _startColumn, _endRow, _startColumn).Merged = true;
            //_sheet.Cells.GetSubrangeAbsolute(_startRow, _startColumn, _endRow, _startColumn).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
            //_sheet.Cells.GetSubrangeAbsolute(_startRow + 1, _startColumn + 1, _endRow, _startColumn + 1).Style = timeFormat;
            if (_rptCounterBalSettleRollInfo.Count == 0) {
                _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            return ExportExcelStream(__excel);

            //end wcf*/
            return __streamArr;
        }
    }
}