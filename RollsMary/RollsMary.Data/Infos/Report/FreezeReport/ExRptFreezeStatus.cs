using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  凍M現況報表
    ///  Export43RptIOUPenaltyStatus
    /// </summary>
    public class ExRptFreezeStatus : BaseExcelReport, IExcelReport {

        public ExRptFreezeStatus(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentName = "";
            string pPenaltyType = "";
            string pUsePeriod = "";
            string pIncludeInactiveAccount = "";
            DateTime? pGenerateDate = null;
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            //if (__valCollect["pShowSettle"] is string) pShowReturn = __valCollect["pShowSettle"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pPenaltyType"] is string) pPenaltyType = __valCollect["pPenaltyType"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pGenerateDate"] is string) pGenerateDate = Utils.StringToDateTime(__valCollect["pGenerateDate"].ToString());
            if (__valCollect["pUsePeriod"] is string) pUsePeriod = __valCollect["pUsePeriod"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptFreezeStatus.xlsx";
            //wcf start
            var rpt = new ReportInfo();
            List<GetRptFreezePenaltyStatusResult> _tmplst = new List<GetRptFreezePenaltyStatusResult>();
            List<GetRptFreezePenaltyStatusResult> _lst = new List<GetRptFreezePenaltyStatusResult>();
            //List<spqGetRptMLookUpResult> _countryName = __wcf.GetMLookUp().Where(q => q.wType == "COUNTRY").ToList();
            List<GetRptLookUpResult> _countryName = rpt.GetRptLookUpList("", "COUNTRY", "", "");

            string _year = pYearMth.Substring(0, 4);
            string _month = pYearMth.Substring(4, 2);
            _tmplst = rpt.GetRptFreezePenaltyStatus(pAgentCodeIn, _year, _month, pLineGrp, pShowLineGrp, pPenaltyType, pShowSubLevel, pGenerateDate, pUsePeriod, pIncludeInactiveAccount);
            //if (_tmplst.Count() > 0) {
            //    foreach (GetRptFreezePenaltyStatusResult _rec in _tmplst)
            //    {
            //        if (!__isMacauTime && _rec.wSettleDate != null) {
            //            _rec.wSettleDate = ((DateTime)_rec.wSettleDate).AddHours(-8).AddHours(__timeZoneDiff);
            //            ((DateTime)_rec.wSettleDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wSettleDate)) ? 1 : 0);
            //        }
            //    }
            //}
            int _excelSheet = 0;
            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
            if (_tmplst.Count > 0) {
                var _headerLst = _tmplst.GroupBy(p => new { p.wLocation, p.wCurrCode }).Select(g => g.First()).ToList();
                foreach (var _header in _headerLst) {
                    _ws = __excel.Worksheets[0];
                    string _sheetName = _countryName.Where(q => q.wCode == _header.wLocation).FirstOrDefault().wTitle + " - " + _header.wCurrCode;

                    if (_excelSheet > 0) {
                        _ws = __excel.Worksheets.AddCopy(_sheetName, _ws);
                    } else {
                        _ws.Name = _sheetName;
                    }
                    _excelSheet++;
                }

                _excelSheet = 0;

                foreach (var _header in _headerLst) {
                    _ws = __excel.Worksheets[_excelSheet];
                    _lst = _tmplst.Where(q => q.wLocation == _header.wLocation && q.wCurrCode == _header.wCurrCode).ToList();
                    _lst = (from e in _lst
                            orderby e.wAgentCode_Display, e.wRefNo, e.wYearMth
                            select e).ToList();

                    //凍M現況報表
                    _ws.Cells["A1"].Value = __compGroupName;
                    _ws.Cells["A1"].Value += "(" + (pPenaltyType == "F" ? Lang.global_txtForeign : (pPenaltyType == "IOU" ? Lang.global_txtSpecialIOULoan : Lang.txtOperating)) + ")" + Lang.typeRFREEZESTATUSRPT_Report;// + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                    //_ws.Cells["A1"].Value += Lang.typeRIOUPENALTYSTARPT_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                    if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                        pAgentCode = rpt.GetAgentByCodeIn(pAgentCodeIn).Select(x => x.wAgentCode ?? "").FirstOrDefault();
                    }
                    _ws.Cells["B2"].Value = (pAgentCode != "") ? (pAgentName + "(" + pAgentCode + ")") : Lang.global_txtAll;
                    _ws.Cells["F2"].Value = pYearMth;//2015/7/29 I -> K
                    _ws.Cells["I2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ") + " (" + __compMainName + ")";

                    //_ws.Cells["H2"].Value = Lang.wCurrCode + ":";
                    _ws.Cells["B3"].Value = _header.wCurrCode;

                    _ws.Cells["F3"].Value = (pShowSubLevel == "Y") ? Lang.txtUnderAgent : Lang.txtOwn;//2015/7/29 
                    //if (pShowReturn == "N")
                    //{
                    //    _ws.Columns["W"].Delete();
                    //    _ws.Columns["V"].Delete();
                    //    _ws.Columns["U"].Delete();
                    //}

                    int _startRowNum = 6;
                    long? _penaltyRID = null;

                    int _rowNum = _startRowNum;
                    string _rowNumStr = _rowNum.ToString();

                    List<int> _subSumRowList = new List<int>();
                    char[] _ALChars = "GIJKL".ToCharArray();
                    //char[] _ALCharsM = "IKUV".ToCharArray(); // + AA
                    //char[] _ALCharsSum = "IKV".ToCharArray();
                    string tmpAgentCode_Display = "";
                    string tmpRefNo = "";
                    string tmpYearMth = "";
                    foreach (var item in _lst) {
                        if (tmpAgentCode_Display != item.wAgentCode_Display || tmpRefNo != item.wRefNo || tmpYearMth != item.wYearMth) {
                            _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["B" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["C" + _rowNumStr].Value = item.wIOUAgentCode_Display;
                            _ws.Cells["D" + _rowNumStr].Value = item.wIOUAgentCName;
                            _ws.Cells["E" + _rowNumStr].Value = item.wRefNo;
                            _ws.Cells["F" + _rowNumStr].Value = item.wCurrCode;
                            _ws.Cells["G" + _rowNumStr].Value = item.wOutStandingAmt;
                            _ws.Cells["H" + _rowNumStr].Value = item.wYearMth;
                            _ws.Cells["I" + _rowNumStr].Value = item.wTotPenaltyAmount;
                            _ws.Cells["J" + _rowNumStr].Value = item.wTotSettleAmount;
                            _ws.Cells["K" + _rowNumStr].Value = item.wTotPenaltyAmount - item.wTotSettleAmount;
                            tmpAgentCode_Display = item.wAgentCode_Display;
                            tmpRefNo = item.wRefNo;
                            tmpYearMth = item.wYearMth;
                        }
                        if ((item.wAmount ?? 0) != 0) {
                            _ws.Cells["L" + _rowNumStr].Value = item.wAmount;
                            _ws.Cells["M" + _rowNumStr].Value = ((DateTime)item.wCurDateTime).ToString("yyyy-MM-dd HH:mm ");
                            _ws.Cells["N" + _rowNumStr].Value = item.wRemark;
                        }
                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        }

                        //foreach (char _c in _ALCharsM) {
                        //    _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //    _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        //}
                        //_ws.Cells["AA" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //_ws.Cells["AA" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        //foreach (char _c in _ALCharsD) {
                        //    _ws.Cells[_c + _rowNumStr].Style.Font.Size = 8;
                        //}

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    CellRange crr = _ws.Rows[_rowNum - 1].Cells;

                    crr["A"].Value = Lang.txtSum + ":";
                    foreach (char _c in _ALChars) {
                        crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                        crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                        crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    }

                    //foreach (char _c in _ALCharsSum) {
                    //    crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                    //    crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                    //    crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    //}

                    // Hide wSiteCName if not 'F'
                    //if (pPenaltyType != "F") {
                    //    _ws.Columns["F"].Hidden = true;
                    //    _ws.Cells["F4"].Value = "";
                    //}
                    _excelSheet++;
                }
            } else {
                _ws = __excel.Worksheets[0];
                //M息現況報表
                _ws.Cells["A1"].Value = __compGroupName;
                _ws.Cells["A1"].Value += "(" + (pPenaltyType == "F" ? Lang.global_txtForeign : (pPenaltyType == "IOU" ? Lang.global_txtSpecialIOULoan : Lang.txtOperating)) + ")" + Lang.typeRIOUPENALTYSTARPT_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                //_ws.Cells["A1"].Value += Lang.typeRIOUPENALTYSTARPT_Report + " (" + ((pShowReturn == "N") ? Lang.txtMRemainderRecord : Lang.txtMReturnRecord) + ")";
                _ws.Cells["B2"].Value = (pAgentCode != "") ? (pAgentName + "(" + pAgentCode + ")") : Lang.global_txtAll;
                _ws.Cells["F2"].Value = pYearMth;
                _ws.Cells["I2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");

                int _startRowNum = 5;

                _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
            }
            //*/
            return ExportExcelStream(__excel);

            // return __streamArr;
        }
    }
}
