using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 4.月結->出糧管理->碼佣糧單
    /// Export4AtRptSalarySummary
    /// </summary>
    public class ExRptSalarySummary : BaseExcelReport, IExcelReport {

        public ExRptSalarySummary(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string pUpdBy = "";
            string pTryRunMode = "";
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pRecSave"] is string) pRecSave = __valCollect["pRecSave"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();

            //pCompNo = 10;
            //pYearMth = "201206";
            //pAgentCodeIns = "1000000158";
            //*wcf start
            ReportInfo _info = new ReportInfo();
            GetRptMthEndResult _item = new GetRptMthEndResult();
            // mCompany _comp = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault();
            // mUsr _usr = __wcf.GetMUsrByRowID(Convert.ToInt64(pUpdBy)).FirstOrDefault();

            //AtRptSalarySummary rptSalarySummary = new AtRptSalarySummary();

            List<GetRptMthEndResult> _monthEndLst = _info.GetMthEndRptHeader(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrp, pTryRunMode).Where(q => q.wCompNo != 30 && q.wCompNo != 35).ToList();
            //List<spqGetCounterRollInfoResult> _RollDataLst = _wcf.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();
            List<GetRptMthEndResult> _monthEndDtlLst = _info.GetMthEndRptDetail(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrp, pTryRunMode).OrderBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();

            string _Path = __currDirectory + "ExcelTemplate\\AtRptSalarySummaryTemp.xlsx";
            __excel.LoadXlsx(_Path, XlsxOptions.None);
            ExcelWorksheet _sheet = __excel.Worksheets[0];

            _sheet.Cells["A1"].Value = String.Format("{0}" + Lang.typeCompAll + "{1}" + Lang.wYear + "{2}" + Lang.txtSalaryTitleEnd, __compGroupName, pYearMth.Substring(0, 4), pYearMth.Substring(4, 2));
            _sheet.Cells["B2"].Value = _monthEndLst.FirstOrDefault().wAgentCode;
            _sheet.Cells["E2"].Value = _monthEndLst.FirstOrDefault().wAgentCName;
            _sheet.Cells["M2"].Value += DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

            CellStyle __commStyle = new CellStyle();
            __commStyle.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
            __commStyle.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
            CellStyle __bottomBorder = new CellStyle();
            __bottomBorder.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
            __bottomBorder.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            int _startColumn = 0;
            int _startRow = 4;
            int _endRow = _startRow;

            DataTable dt = new DataTable();
            dt.Columns.Add("", typeof(string));
            dt.Columns.Add(Lang.txtRollingWithCash, typeof(decimal));
            dt.Columns.Add(Lang.global_txtCommission + "1", typeof(decimal));
            dt.Columns.Add(Lang.txtRollingSO, typeof(decimal));
            dt.Columns.Add(Lang.global_txtCommission + "2", typeof(decimal));
            dt.Columns.Add(Lang.txtRollingIOU, typeof(decimal));
            dt.Columns.Add(Lang.global_txtCommission + "3", typeof(decimal));
            dt.Columns.Add(Lang.txtRollingCIOU, typeof(decimal));
            dt.Columns.Add(Lang.global_txtCommission + "4", typeof(decimal));
            dt.Columns.Add(Lang.txtDrinkTotal, typeof(decimal));
            dt.Columns.Add(Lang.txtDrink, typeof(decimal));
            dt.Columns.Add(Lang.txtExpense, typeof(decimal));
            dt.Columns.Add(Lang.txtDrinkBal, typeof(decimal));
            dt.Columns.Add(Lang.txtExceedExp, typeof(decimal));
            foreach (var item in _monthEndLst) {
                dt.Rows.Add(item.wCompCName, item.wC_Roll, item.wC_Comm, item.wS_Roll, item.wS_Comm, item.wI_Roll, item.wI_Comm, item.wCI_Roll, item.wCI_Comm,
                    item.wCurTotDrink, item.wBFDrink, item.wCurTotExp, item.wDrinkRemain, item.wExpRemain);
            }
            _sheet.InsertDataTable(dt, _startRow, _startColumn, false);
            _endRow = _startRow + dt.Rows.Count;
            _sheet.Cells.GetSubrangeAbsolute(_startRow - 1, 2, _endRow, 2).Style = __commStyle;
            _sheet.Cells.GetSubrangeAbsolute(_startRow - 1, 4, _endRow, 4).Style = __commStyle;
            _sheet.Cells.GetSubrangeAbsolute(_startRow - 1, 6, _endRow, 6).Style = __commStyle;
            _sheet.Cells.GetSubrangeAbsolute(_startRow - 1, 8, _endRow, 8).Style = __commStyle;
            _sheet.Cells.GetSubrangeAbsolute(_startRow, 9, _endRow - 1, 13).Style = __bottomBorder;

            CellRange cr = _sheet.Rows[_endRow].Cells;
            cr["B"].Value = Lang.txtTotal;
            cr["C"].Formula = String.Format("=SUM(C{0}:C{1})", _startRow + 1, _endRow);
            cr["E"].Formula = String.Format("=SUM(E{0}:E{1})", _startRow + 1, _endRow);
            cr["G"].Formula = String.Format("=SUM(G{0}:G{1})", _startRow + 1, _endRow);
            cr["I"].Formula = String.Format("=SUM(I{0}:I{1})", _startRow + 1, _endRow);
            cr["N"].Formula = String.Format("=SUM(N{0}:N{1})", _startRow + 1, _endRow);

            _endRow += 2;
            _sheet.Cells.GetSubrangeRelative(_endRow, 7, 2, 1).Merged = true;
            _sheet.Cells.GetSubrangeRelative(_endRow, 7, 2, 1).Value = Lang.txtBFNotPaid + ":";
            _sheet.Cells.GetSubrangeRelative(_endRow, 7, 2, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            _sheet.Cells[_endRow, 9].Value = _monthEndLst.Sum(x => x.wBFExp);
            _sheet.Cells[_endRow, 9].Style = __bottomBorder;

            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Merged = true;
            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Value = Lang.txtKnownNotPaidThisMth + ":";
            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            //   _sheet.Cells[_endRow, 12].Value = _monthEndLst.Sum(x => x.wExpDeduct);
            _sheet.Cells[_endRow, 12].Style = __bottomBorder;
            _endRow++;
            _sheet.Cells.GetSubrangeRelative(_endRow, 7, 2, 1).Merged = true;
            _sheet.Cells.GetSubrangeRelative(_endRow, 7, 2, 1).Value = Lang.txtBFPenalty + ":";
            _sheet.Cells.GetSubrangeRelative(_endRow, 7, 2, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            _sheet.Cells[_endRow, 9].Value = _monthEndLst.Sum(x => x.wBFPenalty);
            _sheet.Cells[_endRow, 9].Style = __bottomBorder;

            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Merged = true;
            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Value = Lang.txtDeductPenaltyThisMth + ":";
            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            _sheet.Cells[_endRow, 12].Value = _monthEndLst.Sum(x => x.wPenaltyDeduct);
            _sheet.Cells[_endRow, 12].Style = __bottomBorder;
            _endRow += 2;
            _sheet.Cells.GetSubrangeRelative(_endRow, 7, 2, 1).Merged = true;
            _sheet.Cells.GetSubrangeRelative(_endRow, 7, 2, 1).Value = Lang.txtCustomerSign + ":";
            _sheet.Cells.GetSubrangeRelative(_endRow, 7, 2, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            _sheet.Cells[_endRow, 9].Style = __bottomBorder;

            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Merged = true;
            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Value = Lang.txtCutoffTotal + ":";
            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            //_sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Style.Font.Name = "PMingLiU";
            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Style.Font.Size = 24 * 20;
            _sheet.Cells.GetSubrangeRelative(_endRow, 10, 2, 1).Style.Font.Weight = ExcelFont.BoldWeight;
            _sheet.Cells[_endRow, 12].Value = _monthEndLst.Sum(x => x.wCommission);
            _sheet.Cells[_endRow, 12].Style = __bottomBorder;

            // -------------------------------------------------------/
            ExcelWorksheet _sheet2 = __excel.Worksheets[1];

            _sheet2.Cells["A1"].Value = String.Format("{0}" + Lang.wYear + "{1}" + Lang.wMonth + "{2}" + Lang.txtCompUnderAgentProfit, pYearMth.Substring(0, 4), pYearMth.Substring(4, 2), __compGroupName);
            _sheet2.Cells["O2"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            _sheet2.Cells["O3"].Value = Lang.txtPrintLocation + ": " + __compMainName;
            _startColumn = 0;
            _startRow = 4;
            _endRow = _startRow;

            foreach (var item in _monthEndDtlLst) {
                CellRange _row = _sheet2.Rows[_endRow++].Cells;
                //_row["A"].Value = item.wCompCName;
                _row["A"].Value = item.wCageCName;
                _row["B"].Value = item.wDnAgentCode;
                _row["C"].Value = item.wDnAgentCName;
                _row["D"].Value = item.wC_Roll;
                _row["E"].Value = item.wS_Roll;
                _row["F"].Value = item.wI_Roll;
                _row["G"].Value = item.wCI_Roll;
                _row["H"].Formula = String.Format("=SUM(D{0}:G{0})", _endRow);
                _row["I"].Value = item.wC_Comm;
                _row["J"].Value = item.wS_Comm;
                _row["K"].Value = item.wI_Comm;
                _row["L"].Value = item.wCI_Comm;
                _row["M"].Formula = String.Format("=SUM(I{0}:L{0})", _endRow);
                _row["N"].Value = item.wC_Drink;
                _row["O"].Value = item.wS_Drink;
                _row["P"].Value = item.wI_Drink;
                _row["Q"].Value = item.wCI_Drink;
                _row["R"].Formula = String.Format("=SUM(N{0}:Q{0})", _endRow);
            }
            CellRange crr = _sheet2.Rows[_endRow].Cells;
            crr["C"].Value = Lang.txtTotal + ": ";
            crr["C"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            for (int i = 68; i <= 82; i++) // D ~ R
            {
                crr[((char)i).ToString()].Formula = String.Format("=SUM({0}{1}:{0}{2})", ((char)i).ToString(), _startRow + 1, _endRow);
            }
            if (_monthEndDtlLst.Count == 0) {
                _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            return ExportExcelStream(__excel);

            // return __streamArr;
        }
    }
}