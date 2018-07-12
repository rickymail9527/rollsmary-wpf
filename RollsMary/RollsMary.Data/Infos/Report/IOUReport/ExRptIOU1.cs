using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 17.查詢-->IOU狀況查詢->細數表
    /// Export17AtRptIOU1
    /// </summary>
    public class ExRptIOU1 : BaseExcelReport, IExcelReport {

        public ExRptIOU1(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
            if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
            //if (__valCollect["pFDate"] is string) DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            //if (__valCollect["pTDate"] is string) DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompanies"] is string) pCompaniesStr = __valCollect["pCompanies"].ToString();

            string _Path = __currDirectory + "ExcelTemplate\\AtRptIOU1Temp.xlsx";
            __excel.LoadXlsx(_Path, XlsxOptions.None);
            ExcelWorksheet _sheet = __excel.Worksheets[0];
            //借貸細數表
            _sheet.Cells["A1"].Value = __compGroupName + Lang.txtRptIOU1Temp;
            _sheet.Cells["A1"].Value += pLineGrp;
            _sheet.Cells["B2"].Value = pLineGrp;
            _sheet.Cells["B3"].Value = pDate.ToString(ConstantString.STR_DATE);
            _sheet.Cells["B4"].Value = pCompaniesStr;

            _sheet.Cells["H2"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            _sheet.Cells["H3"].Value += __compMainName;

            CellStyle timeFormat = new CellStyle();
            timeFormat.NumberFormat = ConstantString.STR_DATE;

            int _startColumn = 0;
            int _startRow = 6;
            int _endRow = _startRow;
            //*wcf start
            ReportInfo _info = new ReportInfo();
            List<GetRptIOUTranResult> _IOUTranDataLst = _info.GetRptIOUTran(pType, pCompNo, pCompanies, pFAgentCode, pTAgentCode, pFDate, pTDate, pSearchType, pLineGrp).OrderBy(c => c.rAgentCode).ToList();
            if (!__isMacauTime && _IOUTranDataLst.Count() > 0) {
                foreach (GetRptIOUTranResult _rec in _IOUTranDataLst) {
                    if (_rec.rDate != null) {
                        _rec.rDate = ((DateTime)_rec.rDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_rec.rDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.rDate)) ? 1 : 0);
                    }
                }
            }

            List<string> __AgentCodeList = _IOUTranDataLst.OrderBy(x => x.rAgentCode).Select(x => x.rAgentCode).Distinct().ToList();

            DataTable dt = new DataTable();
            dt.Columns.Add(Lang.wDate, typeof(DateTime));
            dt.Columns.Add(DbLang.wShift, typeof(string));
            dt.Columns.Add(DbLang.wRefNo, typeof(string));
            dt.Columns.Add(Lang.txtCompName, typeof(string));
            dt.Columns.Add(Lang.txtBorrower, typeof(string));
            dt.Columns.Add(DbLang.wIOUType, typeof(string));
            dt.Columns.Add(Lang.txtMarkerAmount, typeof(decimal));
            dt.Columns.Add(Lang.txtReturnAmount, typeof(decimal));
            dt.Columns.Add(DbLang.wAmount, typeof(decimal));

            foreach (var agentCode in __AgentCodeList) {
                _sheet.Cells[_startRow, _startColumn].Value = agentCode;
                decimal __rAftAmt = -1;
                foreach (var item in _IOUTranDataLst.Where(x => x.rAgentCode == agentCode)) {
                    if (dt.Rows.Count == 0) {
                        CellRange cr = _sheet.Rows[_startRow].Cells;
                        cr["B"].Value = Lang.txtStaffName;
                        cr["B"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                        cr["B"].Style.VerticalAlignment = VerticalAlignmentStyle.Justify;
                        cr["C"].Value = item.rAgentCName;
                        cr["I"].Value = Lang.txtLeftAmount + ":";
                        cr["I"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                        cr["J"].Value = item.rBefAmt / 10000;
                        __rAftAmt = item.rAftAmt / 10000;
                    }
                    dt.Rows.Add(item.rDate, item.rShift, item.rRefNo, item.rCompCName, item.rBorrower, item.rIOUType, item.rCrdAmt / 10000, item.rDebAmt / 10000, item.rAmount / 10000);
                }
                _sheet.InsertDataTable(dt, _startRow + 1, _startColumn + 1, false);
                _endRow = _startRow + dt.Rows.Count + 1;
                CellRange crr = _sheet.Rows[_endRow].Cells;
                crr["B"].Value = DbLang.wAmount;
                ////crr["B"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                crr["H"].Formula = String.Format("=SUM(H{0}:H{1})", _startRow + 2, _endRow);
                crr["I"].Formula = String.Format("=SUM(I{0}:I{1})", _startRow + 2, _endRow);
                crr["J"].Value = __rAftAmt;
                _sheet.Cells.GetSubrangeAbsolute(_startRow, _startColumn, _endRow, _startColumn).Merged = true;
                _sheet.Cells.GetSubrangeAbsolute(_startRow, _startColumn, _endRow, _startColumn).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                _sheet.Cells.GetSubrangeAbsolute(_startRow + 1, _startColumn + 1, _endRow, _startColumn + 1).Style = timeFormat;
                _startRow = _endRow + 1;
            }

            if (__AgentCodeList.Count == 0) {
                _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }
            // end wcf*/
            ExportExcelStream(__excel);

            return __streamArr;
        }
    }
}