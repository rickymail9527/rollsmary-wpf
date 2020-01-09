using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  凍M歸還報表
    ///  Export44RptIOUPenaltySettle
    /// </summary>
    public class ExRptFreezeSettle : BaseExcelReport, IExcelReport {

        public ExRptFreezeSettle(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentName = "";
            string pLocation = "";
            string pLocationName = "";
            string pIncludeInactiveAccount = "";

            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pMType"] is string) pMType = __valCollect["pMType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptFreezeSettle.xlsx"; //Server.MapPath("~/ExcelTemplate/RptIOUPenaltySettle.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptFreezePenaltySettleResult> _allLst = rpt.GetRptFreezePenaltySettle(pLocation, pLocationGrp, pCompNo, pFDate, pTDate, pAgentCodeIn, pLineGrp, pMType, pIncludeInactiveAccount);
                Dictionary<string, List<GetRptFreezePenaltySettleResult>> _dict = new Dictionary<string, List<GetRptFreezePenaltySettleResult>>();
                if (_allLst.Count() > 0) {
                    string _curCode = "";
                    foreach (GetRptFreezePenaltySettleResult _rec in _allLst) {
                        //if (!__isMacauTime && _rec.wCurDateTime != null) {
                        //    _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                        //    ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        //}
                        _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                        if (_dict.ContainsKey(_curCode)) {
                            _dict[_curCode].Add(_rec);
                        } else {
                            _dict.Add(_curCode, new List<GetRptFreezePenaltySettleResult>() { _rec });
                        }
                    }
                    if (!__isMacauTime) {
                        pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                        pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                    }
                }

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                //else if (__wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && q.wStatus == "A" && (pLocation == "" || q.wLocation == pLocation)).Any())
                //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                else {
                    pCompaniesStr = rpt.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //凍M歸還報表
                _tempWS.Cells["B1"].Value += "(" + (pMType == "F" ? Lang.global_txtForeign : (pMType == "IOU" ? Lang.global_txtSpecialIOULoan : Lang.txtOperating)) + ")";
                _tempWS.Cells["B2"].Value = pLocationName;
                //_tempWS.Cells["F2"].Value = __wcf.GetCurrCode(pLocation);
                _tempWS.Cells["B3"].Value = pCompaniesStr;
                _tempWS.Cells["B4"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _tempWS.Cells["E4"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["I2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["I3"].Value = __compMainName;

                int _tempStartRowNum = 7;
                //long? _penaltyRID = null;
                foreach (KeyValuePair<string, List<GetRptFreezePenaltySettleResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    _ws.Cells["F2"].Value = _itemLst.Key;
                    int _startRowNum = _tempStartRowNum;
                    int _rowNum = _startRowNum;
                    string _rowNumStr = _rowNum.ToString();
                    long _pSettleRID = 0;
                    int _SettleRowNum = _startRowNum;
                    int _i = 0;

                    List<int> _subSumRowList = new List<int>();
                    char[] _ALChars = "".ToCharArray();
                    char[] _ALCharsM = "HI".ToCharArray();
                    //char[] _ALCharsSum = "".ToCharArray();
                    char[] _ALCharsT = "".ToCharArray();

                    List<GetRptFreezePenaltySettleResult> _lst = _itemLst.Value;
                    string tmpAgentCode_Display = "";
                    string tmpRefNo = "";
                    string tmpYearMth = "";
                    foreach (var item in _lst) {
                        // Settle
                        if (tmpAgentCode_Display != item.wAgentCode_Display || tmpRefNo != item.wRefNo || tmpYearMth != item.wYearMth) {
                            _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["B" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["C" + _rowNumStr].Value = item.wIOUAgentCode_Display;
                            _ws.Cells["D" + _rowNumStr].Value = item.wIOUAgentCName;
                            _ws.Cells["E" + _rowNumStr].Value = item.wRefNo;
                            _ws.Cells["F" + _rowNumStr].Value = item.wCurrCode;
                            //_ws.Cells["G" + _rowNumStr].Value = item.wCurDateTime;
                            //_ws.Cells["H" + _rowNumStr].Value = item.wDate;
                            _ws.Cells["G" + _rowNumStr].Value = item.wYearMth;
                            //_ws.Cells["J" + _rowNumStr].Value = ((DateTime)item.wPenaltyDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["H" + _rowNumStr].Value = item.wTotAmount;
                            tmpAgentCode_Display = item.wAgentCode_Display;
                            tmpRefNo = item.wRefNo;
                            tmpYearMth = item.wYearMth;
                        }
                        if (item.wAmount != 0) {
                            _ws.Cells["I" + _rowNumStr].Value = item.wAmount;
                            _ws.Cells["J" + _rowNumStr].Value = ((DateTime)item.wCurDateTime).ToString("yyyy-MM-dd HH:mm ");
                            _ws.Cells["K" + _rowNumStr].Value = item.wRemark;
                        }
                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        }

                        foreach (char _c in _ALCharsM) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _tempStartRowNum.ToString()].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
                // end wcf*/
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
