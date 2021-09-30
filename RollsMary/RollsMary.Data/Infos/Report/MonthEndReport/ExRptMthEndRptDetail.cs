using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 3.出糧下線細數表
    /// Export3MthEndRptDetail
    /// </summary>
    public class ExRptMthEndRptDetail : BaseExcelReport, IExcelReport {

        public ExRptMthEndRptDetail(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pTryRunMode = "";
            //if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();
            //if (__valCollect["pPreview"] is string) pPreview = __valCollect["pPreview"].ToString();
            //*
            var rpt = new ReportInfo();
            // GetCompanyResult _comp = rpt.GetCompany(pCompNo);
            GetRptMUsrByIdResult _usr = rpt.GetMUsrById(Convert.ToInt64(pUpdBy));

            // AtRptSalarySummary_V2 rptSalarySummary = new AtRptSalarySummary_V2();

            List<GetRptMthEndResult> _monthEndDtlLst = rpt.GetMthEndRptDetail(0, string.Empty, pYearMth, pAgentCodeIns, _usr.wLineGrp, "Y", pLocationGrp, pTryRunMode).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();

            try {
                if (pCompNo == 0)
                    pCompaniesStr = Lang.global_txtAll;
                //else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any()) {
                //    pCompaniesStr = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).First().wCName;
                //}
                else {
                    //pCompaniesStr = rpt.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    pCompaniesStr = rpt.GetRptFnCagesStr(string.Empty, string.Empty, pCageCodeIn, StatusType.ALL);
                }

                //if ( _monthEndDtlLst.Count() > 0) {
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _monthEndDtlLst.FirstOrDefault().wAgentCode, PromptUser = false });
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _monthEndDtlLst.FirstOrDefault().wAgentCName, PromptUser = false });
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (_comp != null ? _comp.wCName : ""), PromptUser = false });
                //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });

                if (_monthEndDtlLst.Count() > 0) {
                    foreach (var item in _monthEndDtlLst) {
                        item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                        item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                        item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                        item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                        item.wMI_Roll = item.wMI_Roll == 0 ? null : item.wMI_Roll / 10000;
                    }
                }

                //ExportPDF(rptSalarySummary.Document);
                //}

                string _templatePath = __currDirectory + "ExcelTemplate\\RptMthEndRpt.xlsx";// Server.MapPath("~/ExcelTemplate/RptMthEndRpt.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //_ws.Cells["A1"].Value = pYearMth.Substring(0, 4) + Lang.wYear + pYearMth.Substring(4, 2) + Lang.wMonth + _ws.Cells["A1"].Value + "(" + __compGroupName + ")" + " 集團下線收益";
                _ws.Cells["A1"].Value = pYearMth.Substring(0, 4) + Lang.wYear + pYearMth.Substring(4, 2) + Lang.wMonth + __compGroupName + " 集團下線收益";
                if (pTryRunMode == "1") {
                    _ws.Cells["A1"].Value = _ws.Cells["A1"].Value + " (" + Lang.txtForPreview + ")";
                }
                _ws.Cells["Q2"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE) + " (" + __compMainName + ")";
                //_ws.Cells["B3"].Value = Lang.txtFr +" "  + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                int _startRow = 5;

                if (_monthEndDtlLst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    char[] _ALChars = "IJKLMNOPQRSTUVW".ToCharArray();

                    foreach (var item in _monthEndDtlLst) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode_Display;
                        //_ws.Cells["A" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCName;
                        //_ws.Cells["C" + _rowNumStr].Value = item.wDnAgentCode;
                        _ws.Cells["C" + _rowNumStr].Value = item.wDnAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = item.wDnAgentCName;
                        //_ws.Cells["E" + _rowNumStr].Value = item.wCompCName;
                        _ws.Cells["E" + _rowNumStr].Value = item.wCageCName;
                        _ws.Cells["F" + _rowNumStr].Value = (item.wShowType == "" ? "A" : item.wShowType) + (item.wCustType == 'Y' ? "," + Lang.txtNonDoubleIdentity : "");
                        _ws.Cells["G" + _rowNumStr].Value = item.wChipCode + "," + item.wPlayTypeName;
                        _ws.Cells["H" + _rowNumStr].Value = item.wCurrCode;
                        _ws.Cells["I" + _rowNumStr].Value = item.wC_Roll;
                        _ws.Cells["J" + _rowNumStr].Value = item.wS_Roll;
                        _ws.Cells["K" + _rowNumStr].Value = item.wI_Roll;
                        _ws.Cells["L" + _rowNumStr].Value = item.wCI_Roll;
                        _ws.Cells["M" + _rowNumStr].Value = item.wMI_Roll;
                        _ws.Cells["N" + _rowNumStr].Value = item.wAllRoll;
                        _ws.Cells["O" + _rowNumStr].Value = item.wC_Comm;
                        _ws.Cells["P" + _rowNumStr].Value = item.wS_Comm;
                        _ws.Cells["Q" + _rowNumStr].Value = item.wI_Comm;
                        _ws.Cells["R" + _rowNumStr].Value = item.wCI_Comm;
                        _ws.Cells["S" + _rowNumStr].Value = item.wMI_Comm;
                        _ws.Cells["T" + _rowNumStr].Value = item.wAllComm;
                        _ws.Cells["U" + _rowNumStr].Value = item.wC_Drink;
                        _ws.Cells["V" + _rowNumStr].Value = item.wS_Drink;
                        _ws.Cells["W" + _rowNumStr].Value = item.wI_Drink;
                        _ws.Cells["X" + _rowNumStr].Value = item.wCI_Drink;
                        _ws.Cells["Y" + _rowNumStr].Value = item.wMI_Drink;
                        _ws.Cells["Z" + _rowNumStr].Value = item.wAllDrink;

                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0;-#,##0.0";
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    int _endRow = _rowNum;
                    if (_endRow > 0) {
                        CellRange crr = _ws.Rows[_endRow - 1].Cells;
                        crr["F"].Value = Lang.txtSum + ":";
                        crr["F"].Style.FillPattern.SetSolid(Color.LightGray);
                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                            crr[_c.ToString()].Style.NumberFormat = "#,##0.0;-#,##0.0";
                            crr[_c.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            crr[_c.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                        }
                    }

                    if (!rpt.IsManilaLocationGrp(pLocationGrp)) {
                        _ws.Columns["G"].Hidden = true;
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //  SysUtil.WriteEvtLog("error", "ExcelExport-ExportAtRptChipTran excel", ex);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            // * */
            return __streamArr;
        }
    }
}