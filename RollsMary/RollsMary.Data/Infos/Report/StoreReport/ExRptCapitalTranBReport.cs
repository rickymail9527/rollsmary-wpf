using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report.Store {

    /// <summary>
    /// 22.存卡報表 (凍M) (保證金卡,營運卡)
    /// Export22CapitalTranBReport
    /// </summary>
    public class ExRptCapitalTranBReport : BaseExcelReport, IExcelReport {

        public ExRptCapitalTranBReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pCustName = "";
            string pLocation = "";
            string pLocationName = "";
            string pIsInternal = "N";
            string pIsInternalUse = "N";
            bool pShowUsrId = true;
            string pIsSysTran = "";
            string pShowPJHold = "N";
            string pShowStoreHoldM = "N";

            if (__valCollect["pSelectAgentCName"] is string) pAgentCName = __valCollect["pSelectAgentCName"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pTranType"] is string) pTranType = __valCollect["pTranType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCustCName"] is string) pCustName = __valCollect["pCustCName"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pIsInternal"] is string) pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["pIsInternalUse"] is string) pIsInternalUse = __valCollect["pIsInternalUse"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIsSysTran"] is string) pIsSysTran = __valCollect["pIsSysTran"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pShowPJHold"] is string) pShowPJHold = __valCollect["pShowPJHold"].ToString();
            if (__valCollect["pShowStoreHoldM"] is string) pShowStoreHoldM = __valCollect["pShowStoreHoldM"].ToString();
            string _templatePath = __currDirectory + "ExcelTemplate\\RptCapitalTranB.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                if (pCompNo == 0)
                    pCompaniesStr = Lang.global_txtAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }
                List<GetRptChipCapitalTranByTypeResult> _lstMain = _info.GetChipCapitalTranByType(pAgentCodeIn, pTranType, pType, pLineGrp, pFDate, pTDate, pCompNo, pCageCodeIn, pAgentCName, pCustName, "", "CH", 0, pLocation, pLocationGrp, pIsInternal, "", pIsInternalUse, pIsSysTran, pIncludeInactiveAccount, "", pShowPJHold, pShowStoreHoldM);

                if (!__isMacauTime && _lstMain.Count() > 0) {
                    foreach (GetRptChipCapitalTranByTypeResult _rec in _lstMain) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                    }
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //存卡報表
                string _reportName = "";
                if (pType == "F") {
                    _reportName = Lang.typeCAPITALTRANF_Report;
                } else if (pType == "S") {
                    _reportName = Lang.typeCAPITALTRANS_Report;
                } else if (pType == "C") {
                    _reportName = Lang.typeCAPITALTRANC_Report;
                } else if (pType == "H") {
                    _reportName = Lang.typeCAPITALTRANH_Report;
                } else if (pType == "O") {
                    _reportName = Lang.typeCAPITALTRANO_Report;
                } else if (pType == "G") {
                    _reportName = Lang.typeCAPITALTRANG_Report;
                }
                _ws.Cells["A1"].Value = __compGroupName + _reportName;
                _ws.Cells["A1"].Value += ("(" + pCompaniesStr + ")");
                _ws.Cells["B3"].Value = pAgentCName;// +((pAgentCodeIn != "") ? ("(" + pAgentCodeIn + ")") : "");
                if (String.IsNullOrEmpty(pAgentCName))
                    _ws.Cells["B3"].Value = Lang.global_txtAll;
                _ws.Cells["L2"].Value = __compMainName;
                _ws.Cells["L4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["B4"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _ws.Cells["B2"].Value = pLocationName;

                if (_lstMain.Count == 0) {
                    _ws.Cells["A6"].Value = Lang.txtMsgNoRecord;
                }

                var _Currlst = from q in _lstMain
                               group q.wCurrCode
                               by new { q.wCurrCode };

                int _CurWorksheets = 0;

                //loop for add sheets
                foreach (var _Curr in _Currlst) {
                    _ws = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode, _ws);
                    } else {
                        _ws.Name = string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode;
                    }

                    _ws.Cells["E2"].Value = _info.GetCurrencyCode(pLocation);

                    _CurWorksheets++;
                }

                //reset sheet
                _CurWorksheets = 0;
                foreach (var _Curr in _Currlst) {
                    int _startRow = 6;

                    _ws = __excel.Worksheets[_CurWorksheets];

                    List<GetRptChipCapitalTranByTypeResult> _lst = _lstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                    if (_lst.Count() > 0) {
                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();
                        char[] _ALChars = "H".ToCharArray();

                        foreach (var item in _lst) {
                            _ws.Cells["A" + _rowNumStr].Value = item.wCurDateTime.ToString(ConstantString.STR_DATEMINUTE);
                            //_ws.Cells["B" + _rowNumStr].Value = item.wCompCName;
                            _ws.Cells["B" + _rowNumStr].Value = item.wCageCName;
                            _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["E" + _rowNumStr].Value = item.wDepositor;
                            _ws.Cells["F" + _rowNumStr].Value = item.wIOURefNo;
                            _ws.Cells["G" + _rowNumStr].Value = item.wTranTypeDesc;
                            _ws.Cells["H" + _rowNumStr].Value = ((item.wCashChip_Num / 10000) * ((item.wTranType == "CS") ? 1 : -1));
                            _ws.Cells["I" + _rowNumStr].Value = (item.wTotalSetAmt / 10000 ?? 0).ToString("0.####");
                            _ws.Cells["J" + _rowNumStr].Value = ((item.wGrpTotAmt_Cash ?? 0) / (decimal)10000.0).ToString("0.####");
                            _ws.Cells["K" + _rowNumStr].Value = item.wRemark;
                            _ws.Cells["L" + _rowNumStr].Value = item.wSysRemark;
                            _ws.Cells["M" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                            _ws.Cells["N" + _rowNumStr].Value = pShowUsrId ? item.wUsrId : item.wUserName;

                            foreach (char _c in _ALChars) {
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }

                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                        int _endRow = _rowNum;
                        if (_endRow > 0) {
                            CellRange crr = _ws.Rows[_endRow - 1].Cells;
                            crr["G"].Value = Lang.txtSum + ":";
                            foreach (char _c in _ALChars) {
                                crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                                crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                crr[_c.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }
                            char[] _ALCharsAll = "GH".ToCharArray();
                            foreach (char _c in _ALCharsAll) {
                                crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                        }
                    }
                    _CurWorksheets++;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
