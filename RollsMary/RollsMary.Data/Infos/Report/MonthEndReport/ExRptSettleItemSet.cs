using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 1.月結->佣金設定表->報表
    /// Export1AtRptSettleItemSet
    /// </summary>
    public class ExRptSettleItemSet : BaseExcelReport, IExcelReport {

        public ExRptSettleItemSet(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string pYearMth = "";
            string pCageCodeIn = "";
            string pRollTypeCode = "";
            string pStatus = "";
            string pAgentCodeIn = "";
            string pAgentSrcMode = "";
            string pAgentCName = "";
            string pAgentEName = "";
            string pTel = "";
            string pLang = "";
            string pRollingOnly = "";
            decimal pCommRate = 0;
            decimal pDrinkRate = 0;
            DateTime pOpenFrDate = DateTime.MinValue;
            DateTime pOpenToDate = DateTime.MinValue;

            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pRollTypeCode"] is string) pRollTypeCode = __valCollect["pRollTypeCode"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentSrcMode"] is string) pAgentSrcMode = __valCollect["pAgentSrcMode"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pAgentEName"] is string) pAgentEName = __valCollect["pAgentEName"].ToString();
            if (__valCollect["pTel"] is string) pTel = __valCollect["pTel"].ToString();
            if (__valCollect["pLang"] is string) pLang = __valCollect["pLang"].ToString();
            if (__valCollect["pCommRate"] is string) if (!Decimal.TryParse(__valCollect["pCommRate"].ToString(), out pCommRate)) pCommRate = -1;
            if (__valCollect["pDrinkRate"] is string) if (!Decimal.TryParse(__valCollect["pDrinkRate"].ToString(), out pDrinkRate)) pDrinkRate = -1;
            if (__valCollect["pRollingOnly"] is string) pRollingOnly = __valCollect["pRollingOnly"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _templateSettlePath = __currDirectory + "ExcelTemplate\\AtRptSettleItemSet.xlsx";

            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                }
                //*if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Any()) {
                //   pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Select(q => q.wCName).ToArray<string>());
                //  }

                // Get Default Setting

                List<GetSettleItemSetResult> _recDefaultLst = _info.GetSettleItemSet(pCompNo, pCageCodeIn, pYearMth, pRollTypeCode, "D", "", "", "0", "", "", "", "", null, null, -1, -1, "N", pLineGrp)
                                                                     .OrderBy(q => q.wAgentCode).ThenBy(q => q.wAgentCode09).ThenBy(q => q.wAgentCode08).ThenBy(q => q.wAgentCode07)
                                                                     .ThenBy(q => q.wAgentCode06).ThenBy(q => q.wAgentCode05).ThenBy(q => q.wAgentCode04).ThenBy(q => q.wAgentCode03)
                                                                     .ThenBy(q => q.wAgentCode02).ThenBy(q => q.wAgentCode01).ToList<GetSettleItemSetResult>();
                GetSettleItemSetResult _recDefault = null;
                if (_recDefaultLst.Count() > 0)
                    _recDefault = _recDefaultLst.First();

                // Get Agent Individual Setting
                List<GetSettleItemSetResult> _recList = _info.GetSettleItemSet(pCompNo, pCageCodeIn, pYearMth, pRollTypeCode, pType, pStatus, pAgentCodeIn, pAgentSrcMode,
                                                                    pAgentCName, pAgentEName, pTel, pLang,
                                                                    ((__valCollect["pOpenFrDate"] is string) &&
                                                                     (DateTime.TryParse(__valCollect["pOpenFrDate"].ToString(), out pOpenFrDate)))
                                                                     ? pOpenFrDate : (DateTime?)null,
                                                                    ((__valCollect["pOpenToDate"] is string) &&
                                                                     (DateTime.TryParse(__valCollect["pOpenToDate"].ToString(), out pOpenToDate)))
                                                                     ? pOpenToDate : (DateTime?)null,
                                                                    pCommRate, pDrinkRate, pRollingOnly, pLineGrp);

                _recList = _recList.OrderBy(q => q.wAgentCode)
                                        .ThenBy(q => q.wAgentCode09).ThenBy(q => q.wAgentCode08).ThenBy(q => q.wAgentCode07)
                                        .ThenBy(q => q.wAgentCode06).ThenBy(q => q.wAgentCode05).ThenBy(q => q.wAgentCode04).ThenBy(q => q.wAgentCode03)
                                        .ThenBy(q => q.wAgentCode02).ThenBy(q => q.wAgentCode01).ToList<GetSettleItemSetResult>();
                // Set all empty agentCode to null
                foreach (GetSettleItemSetResult _r in _recList) {
                    if (_r.wAgentCode == null || _r.wAgentCode == "") {
                        _r.wCommRate = null;
                        _r.wDrinkRate = null;
                    }
                    if (_r.wAgentCode08 == null || _r.wAgentCode08 == "") {
                        _r.wCommRate08 = null;
                        _r.wDrinkRate08 = null;
                    }
                    if (_r.wAgentCode07 == null || _r.wAgentCode07 == "") {
                        _r.wCommRate07 = null;
                        _r.wDrinkRate07 = null;
                    }
                    if (_r.wAgentCode06 == null || _r.wAgentCode06 == "") {
                        _r.wCommRate06 = null;
                        _r.wDrinkRate06 = null;
                    }
                    if (_r.wAgentCode05 == null || _r.wAgentCode05 == "") {
                        _r.wCommRate05 = null;
                        _r.wDrinkRate05 = null;
                    }
                    if (_r.wAgentCode04 == null || _r.wAgentCode04 == "") {
                        _r.wCommRate04 = null;
                        _r.wDrinkRate04 = null;
                    }
                    if (_r.wAgentCode03 == null || _r.wAgentCode03 == "") {
                        _r.wCommRate03 = null;
                        _r.wDrinkRate03 = null;
                    }
                    if (_r.wAgentCode01 == null || _r.wAgentCode01 == "") {
                        _r.wCommRate01 = null;
                        _r.wDrinkRate01 = null;
                    }
                    if (_r.wIntroAgentCode01 == null || _r.wIntroAgentCode01 == "") {
                        _r.wIntroCommRate01 = null;
                        _r.wIntroDrinkRate01 = null;
                    }
                }

                // Export to Excel
                __excel.LoadXlsx(_templateSettlePath, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                int _startRow = 5;
                //佣金設定表
                _ws.Cells["A2"].Value = __compGroupName + Lang.txtRptSettleItemSet;
                _ws.Cells["A1"].Value = pCompaniesStr;
                _ws.Cells["D3"].Value = pRollTypeCode;
                //_ws.Cells["Y3"].Value = DateTime.Now.ToString("yyyy-MM-dd 00:00 ");
                _ws.Cells["AJ3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ") + " (" + __compMainName + ")";
                // Default Setting
                _ws.Cells["D" + _startRow].Value = (_recDefault.wCommRate == 0) ? null : _recDefault.wCommRate;
                _ws.Cells["E" + _startRow].Value = (_recDefault.wDrinkRate == 0) ? null : _recDefault.wDrinkRate;
                _ws.Cells["G" + _startRow].Value = (_recDefault.wCommRate08 == 0) ? null : _recDefault.wCommRate08;
                _ws.Cells["I" + _startRow].Value = (_recDefault.wDrinkRate08 == 0) ? null : _recDefault.wDrinkRate08;
                _ws.Cells["J" + _startRow].Value = (_recDefault.wCommRate07 == 0) ? null : _recDefault.wCommRate07;
                _ws.Cells["K" + _startRow].Value = (_recDefault.wDrinkRate07 == 0) ? null : _recDefault.wDrinkRate07;
                _ws.Cells["M" + _startRow].Value = (_recDefault.wCommRate06 == 0) ? null : _recDefault.wCommRate06;
                _ws.Cells["N" + _startRow].Value = (_recDefault.wDrinkRate06 == 0) ? null : _recDefault.wDrinkRate06;
                _ws.Cells["P" + _startRow].Value = (_recDefault.wCommRate05 == 0) ? null : _recDefault.wCommRate05;
                _ws.Cells["Q" + _startRow].Value = (_recDefault.wDrinkRate05 == 0) ? null : _recDefault.wDrinkRate05;
                _ws.Cells["S" + _startRow].Value = (_recDefault.wCommRate04 == 0) ? null : _recDefault.wCommRate04;
                _ws.Cells["T" + _startRow].Value = (_recDefault.wDrinkRate04 == 0) ? null : _recDefault.wDrinkRate04;
                _ws.Cells["V" + _startRow].Value = (_recDefault.wCommRate03 == 0) ? null : _recDefault.wCommRate03;
                _ws.Cells["W" + _startRow].Value = (_recDefault.wDrinkRate03 == 0) ? null : _recDefault.wDrinkRate03;
                _ws.Cells["Y" + _startRow].Value = (_recDefault.wCommRate02 == 0) ? null : _recDefault.wCommRate02;
                _ws.Cells["Z" + _startRow].Value = (_recDefault.wDrinkRate02 == 0) ? null : _recDefault.wDrinkRate02;
                _ws.Cells["AB" + _startRow].Value = (_recDefault.wCommRate01 == 0) ? null : _recDefault.wCommRate01;
                _ws.Cells["AC" + _startRow].Value = (_recDefault.wDrinkRate01 == 0) ? null : _recDefault.wDrinkRate01;
                _ws.Cells["AE" + _startRow].Value = (_recDefault.wCompCommRate == 0) ? null : _recDefault.wCompCommRate;
                _ws.Cells["AF" + _startRow].Value = (_recDefault.wCompDrinkRate == 0) ? null : _recDefault.wCompDrinkRate;
                _ws.Cells["AH" + _startRow].Value = _recDefault.wDrinkToCashRate_Share;
                _ws.Cells["AI" + _startRow].Value = _recDefault.wDrinkToCashRate;
                _ws.Cells["AJ" + _startRow].Value = _recDefault.wRemark;
                _ws.Cells["AK" + _startRow].Value = (_recDefault.wCommRateTot == 0) ? null : _recDefault.wCommRateTot;
                _ws.Cells["AL" + _startRow].Value = (_recDefault.wDrinkRateTot == 0) ? null : _recDefault.wDrinkRateTot;
                // Detail Setting
                _startRow = _startRow + 2;
                if (_recList.Count > 0) {
                    string _rowId = _startRow.ToString();
                    int _i = 1;
                    ExcelRow _totalAmt = _ws.Rows[6];

                    for (int _j = 0; _j < _recList.Count; _j++) {
                        GetSettleItemSetResult item = _recList[_j];

                        _i = 1;

                        _ws.Rows[_startRow - 1].InsertCopy(1, _totalAmt);
                        _ws.Rows[_startRow - 1].AutoFit();

                        _ws.Cells["A" + _rowId].Value = _info.GetCurrencyList(item.wCurrCode).FirstOrDefault()?.wCName;
                        _ws.Cells["B" + _rowId].Value = item.wEnableAppsSetting == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                        _ws.Cells["C" + _rowId].Value = item.wAgentCode;
                        _ws.Cells["D" + _rowId].Value = (item.wCommRate == 0) ? null : item.wCommRate;
                        _ws.Cells["E" + _rowId].Value = (item.wDrinkRate == 0) ? null : item.wDrinkRate;
                        _ws.Cells["G" + _rowId].Value = item.wAgentCode08;
                        _ws.Cells["G" + _rowId].Value = (item.wCommRate08 == 0) ? null : item.wCommRate08;
                        _ws.Cells["H" + _rowId].Value = (item.wDrinkRate08 == 0) ? null : item.wDrinkRate08;
                        _ws.Cells["I" + _rowId].Value = item.wAgentCode07;
                        _ws.Cells["J" + _rowId].Value = (item.wCommRate07 == 0) ? null : item.wCommRate07;
                        _ws.Cells["K" + _rowId].Value = (item.wDrinkRate07 == 0) ? null : item.wDrinkRate07;
                        _ws.Cells["L" + _rowId].Value = item.wAgentCode06;
                        _ws.Cells["M" + _rowId].Value = (item.wCommRate06 == 0) ? null : item.wCommRate06;
                        _ws.Cells["N" + _rowId].Value = (item.wDrinkRate06 == 0) ? null : item.wDrinkRate06;
                        _ws.Cells["O" + _rowId].Value = item.wAgentCode05;
                        _ws.Cells["P" + _rowId].Value = (item.wCommRate05 == 0) ? null : item.wCommRate05;
                        _ws.Cells["Q" + _rowId].Value = (item.wDrinkRate05 == 0) ? null : item.wDrinkRate05;
                        _ws.Cells["R" + _rowId].Value = item.wAgentCode04;
                        _ws.Cells["S" + _rowId].Value = (item.wCommRate04 == 0) ? null : item.wCommRate04;
                        _ws.Cells["T" + _rowId].Value = (item.wDrinkRate04 == 0) ? null : item.wDrinkRate04;
                        _ws.Cells["U" + _rowId].Value = item.wAgentCode03;
                        _ws.Cells["V" + _rowId].Value = (item.wCommRate03 == 0) ? null : item.wCommRate03;
                        _ws.Cells["W" + _rowId].Value = (item.wDrinkRate03 == 0) ? null : item.wDrinkRate03;
                        _ws.Cells["X" + _rowId].Value = item.wAgentCode02;
                        _ws.Cells["Y" + _rowId].Value = (item.wCommRate02 == 0) ? null : item.wCommRate02;
                        _ws.Cells["Z" + _rowId].Value = (item.wDrinkRate02 == 0) ? null : item.wDrinkRate02;
                        _ws.Cells["AA" + _rowId].Value = item.wAgentCode01;
                        _ws.Cells["AB" + _rowId].Value = (item.wCommRate01 == 0) ? null : item.wCommRate01;
                        _ws.Cells["AC" + _rowId].Value = (item.wDrinkRate01 == 0) ? null : item.wDrinkRate01;
                        _ws.Cells["AD" + _rowId].Value = item.wAgentCode00;
                        _ws.Cells["AE" + _rowId].Value = (item.wCompCommRate == 0) ? null : item.wCompCommRate;
                        _ws.Cells["AF" + _rowId].Value = (item.wCompDrinkRate == 0) ? null : item.wCompDrinkRate;
                        _ws.Cells["AG" + _rowId].Value = item.wIntroAgentCode01;
                        _ws.Cells["AH" + _rowId].Value = (item.wIntroCommRate01 == 0) ? null : item.wIntroCommRate01;
                        _ws.Cells["AI" + _rowId].Value = (item.wIntroDrinkRate01 == 0) ? null : item.wIntroDrinkRate01;
                        _ws.Cells["AJ" + _rowId].Value = item.wRemark;
                        _ws.Cells["AK" + _rowId].Value = (item.wCommRateTot == 0) ? null : item.wCommRateTot;
                        _ws.Cells["AL" + _rowId].Value = (item.wDrinkRateTot == 0) ? null : item.wDrinkRateTot;

                        // Set Border Line
                        char[] _Col_Line = "BEHKNQTWZ".ToCharArray();
                        foreach (char _c in _Col_Line) {
                            _ws.Cells[_c + _rowId].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        }
                        _ws.Cells["AC" + _rowId].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["AF" + _rowId].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["AI" + _rowId].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["AJ" + _rowId].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["AL" + _rowId].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);

                        _startRow++;
                        _rowId = _startRow.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                //end wcf*/
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}