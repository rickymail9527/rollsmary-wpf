using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 9.貸款管理Entry - 借貸報表
    /// Export8VwIOUTranByCage
    /// </summary>
    public class ExRptVwIOUTranByCage : BaseExcelReport, IExcelReport {

        public ExRptVwIOUTranByCage(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string pStatus = "";
            string pAllLevelAgentCodeIn = "";
            string pIOUType = "";
            if (__valCollect["pAllLevelAgentCodeIn"] is string) pAllLevelAgentCodeIn = __valCollect["pAllLevelAgentCodeIn"].ToString();
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIOUType"] is string) pIOUType = __valCollect["pIOUType"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptIOUTranByCage.xlsx";

            try {
                ReportInfo _info = new ReportInfo();
                //*wcf start
                if (pCompNo == 0) {
                    pCompaniesStr = Lang.global_txtAll;
                } else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(string.Empty, string.Empty, pCompNo);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }
                //else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any()) {
                //    pCompaniesStr = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).First().wCName;
                //}
                List<GetRptIOUTranByCageByFilterResult> _lst = _info.GetVwIOUTranByCageByFilter(pAllLevelAgentCodeIn, pStatus, pFDate, pTDate, pCompNo, pRefNo, pLineGrp, pIOUType, pLocationGrp).Where(q => q.wCurrCode == pCurrCode || pCurrCode == "").ToList();
                // IQueryable<vwIOUTran> _lst = __wcf.GetVwIOUTranByCageByFilter(pAllLevelAgentCodeIn, pStatus, pFDate, pTDate, pCompNo, pRefNo, pLineGrp, pIOUType);
                _lst = _lst.OrderByDescending(q => q.wCurDateTime).ToList();

                if (!__isMacauTime && _lst.Count() > 0) {
                    pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                    foreach (GetRptIOUTranByCageByFilterResult _rec in _lst) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = _rec.wCurDateTime.AddHours(-8).AddHours(__timeZoneDiff);
                            _rec.wCurDateTime.AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime(_rec.wCurDateTime)) ? 1 : 0);
                        }
                        if (_rec.wOrgDate != null) {
                            _rec.wOrgDate = ((DateTime)_rec.wOrgDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wOrgDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wOrgDate)) ? 1 : 0);
                        }
                    }
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //貸款報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.rIOUTranByCageReport;
                _ws.Cells["A1"].Value += ("(" + pCompaniesStr + ")");
                _ws.Cells["B2"].Value = (pStatus == "O") ? Lang.txtOnlyIOUStatusOpen : (pStatus == "C") ? Lang.txtOnlyIOUStatusComplete : "";
                //_ws.Cells["B4"].Value = pAgentCName;
                //if (_ws.Cells["B4"].Value.ToString() == "")
                //    _ws.Cells["B4"].Value = Lang.global_txtAll;
                _ws.Cells["O2"].Value = __compMainName;
                _ws.Cells["O3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["B3"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    //char[] _ALChars = "FG".ToCharArray();
                    char[] _ALChars_DecPls = "FGH".ToCharArray();

                    foreach (var item in _lst) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wCompCName;
                        _ws.Cells["B" + _rowNumStr].Value = item.wRefNo;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["E" + _rowNumStr].Value = item.wBorrower;
                        _ws.Cells["F" + _rowNumStr].Value = item.wAmount / 10000;
                        _ws.Cells["G" + _rowNumStr].Value = item.wPendingAmount / 10000;
                        _ws.Cells["H" + _rowNumStr].Value = item.wPenaltyRtnAmount / 10000;
                        _ws.Cells["I" + _rowNumStr].Value = (item.wTranType == "IO") ? Lang.txtTranGroupI
                                                           : (item.wTranType == "IR") ? Lang.txtTranGroupReI
                                                           : (item.wTranType == "SO") ? Lang.txtSO
                                                           : (item.wTranType == "SR") ? Lang.txtTranGroupReS
                                                           : (item.wTranType == "CIO") ? Lang.txtComIOU
                                                           : (item.wTranType == "CIR") ? Lang.txtTranGroupReCI
                                                           : "";

                        _ws.Cells["J" + _rowNumStr].Value = item.wCreditDay;
                        //少了wDaysPassed，要加回來..... _ws.Cells["K" + _rowNumStr].Value = item.wDaysPassed;
                        _ws.Cells["L" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["M" + _rowNumStr].Value = (item.wTranType == "SO" || item.wTranType == "IO" || item.wTranType == "CIO") ? item.wCurDateTime.ToString("yy-MM-dd HH:mm") : "";
                        _ws.Cells["N" + _rowNumStr].Value = (item.wTranType == "SR" || item.wTranType == "IR" || item.wTranType == "CIR") ? item.wCurDateTime.ToString("yy-MM-dd HH:mm") : "";
                        _ws.Cells["O" + _rowNumStr].Value = (item.wOrgDate == null) ? "" : ((DateTime)item.wOrgDate).ToString("yy-MM-dd HH:mm");
                        _ws.Cells["P" + _rowNumStr].Value = item.wUserName;

                        //foreach (char _c in _ALChars) {
                        //    _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;#,##0";
                        //    _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //}
                        foreach (char _c in _ALChars_DecPls) {
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    int _endRow = _rowNum;
                    if (_endRow > 0) {
                        CellRange crr = _ws.Rows[_endRow - 1].Cells;
                        crr["E"].Value = Lang.txtSum + ":";
                        //foreach (char _c in _ALChars) {
                        //    crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                        //    crr[_c.ToString()].Style.NumberFormat = "#,##0;#,##0";
                        //    crr[_c.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //}
                        foreach (char _c in _ALChars_DecPls) {
                            crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                            crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            crr[_c.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        }
                        char[] _ALCharsAll = "EFGH".ToCharArray();
                        foreach (char _c in _ALCharsAll) {
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                // *wcf end*/
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}