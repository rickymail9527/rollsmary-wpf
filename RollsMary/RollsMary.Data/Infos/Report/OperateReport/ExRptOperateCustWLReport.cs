using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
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
    /// 77. 營運系統-->客人上/下數報表
    ///  Export77RptOperateCustWLReport
    /// </summary>
    public class ExRptOperateCustWLReport : BaseExcelReport, IExcelReport {

        public ExRptOperateCustWLReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            DateTime? pFDate = null;
            DateTime? pTDate = null;
            string pShowCompWinLoss = "";
            string pShowType = "";
            string pCurrCodeType = "";
            int pIntroduceMode = 0;
            Int64 pOperateCompRID = 0;
            int _sBase = 10000;
            string pIncludeInfo = "";
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pShowCompWinLoss"] is string) pShowCompWinLoss = __valCollect["pShowCompWinLoss"].ToString();
            if (__valCollect["pShowType"] is string) pShowType = __valCollect["pShowType"].ToString();
            if (__valCollect["pIntroduceMode"] is string) int.TryParse(__valCollect["pIntroduceMode"].ToString(), out pIntroduceMode);
            if (__valCollect["pOperateCompRID"] is string) Int64.TryParse(__valCollect["pOperateCompRID"].ToString(), out pOperateCompRID);
            if (__valCollect["pIncludeInfo"] is string) pIncludeInfo = __valCollect["pIncludeInfo"].ToString();
            if (__valCollect["pCurrCodeType"] is string) pCurrCodeType = __valCollect["pCurrCodeType"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            pIncludeInfo = RollsMary.Share.Global.OptionLst.OperateInfoDetailOptLst.Options.Where(p => p.Key == pIntroduceMode.ToString()).Select(P => P.Title).FirstOrDefault();
            string _templatePath = __currDirectory + (pCurrCodeType == "A" ? "ExcelTemplate\\RptOperateCustWinLossTemp.xlsx" : "ExcelTemplate\\RptOperateCustWinLossByCurrCodeTemp.xlsx");

            ReportInfo _info = new ReportInfo();
            try {
                if (pCompNo == 0) {
                    pCompaniesStr = Lang.global_txtAll;
                } else if (pCompNo > 0) {
                    //__comp = _wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault().wCName;
                    pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                }
                //remove temp for run
                // else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                // pCompaniesStr = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).First().wCName;
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //營運系統-->客人上/下數報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtOperateCustWLReport;
                _ws.Cells["H3"].Value = pShowType == "O" ? Lang.global_txtSettleStatusOutstanding : Lang.txtSettleStatusSettled;
                _ws.Cells["B3"].Value = Lang.txtFr + ((pFDate == null) ? "" : pFDate.Value.ToString(ConstantString.STR_DATE)) + Lang.global_txtTo + ((pTDate == null) ? "" : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["U3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["T3"].Value = __compMainName;
                _ws.Cells["N3"].Value = pIncludeInfo;

                List<GetRptOperateWinLossCustResult> _lst = _info.GetRptOperateWinLossCust(pCurrCodeType, pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pOperateCompRID, pIncludeInactiveAccount).ToList();

                _ws = LoadInfo(_ws, _lst, pShowCompWinLoss, _sBase, pCurrCodeType);

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }

            return __streamArr;
        }

        private ExcelWorksheet LoadInfo(ExcelWorksheet _tempWS, List<GetRptOperateWinLossCustResult> _winLossCustLst, string pShowCompWinLoss, int _sBase, string pCurrCodeType) {
            int _startRow = 5;
            string prevAgentCodeIn = "";
            char[] borderCells = "LMNOPQRSTUV".ToCharArray();//"JKLMNOPQRS".ToCharArray();
            char[] highlightCells = "ABCDEFGHIJKLMNOP".ToCharArray();
            if (_winLossCustLst != null && _winLossCustLst.Count > 0) {

                //char[] _ALChars = "L".ToCharArray();
                if (!__isMacauTime) {
                    foreach (var _rec in _winLossCustLst) {
                        if (_rec.wStartDateTime != null) {
                            _rec.wStartDateTime = ((DateTime)_rec.wStartDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wStartDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wStartDateTime)) ? 1 : 0);
                        }
                    }
                }

                Dictionary<string, List<GetRptOperateWinLossCustResult>> _dict = GetRptDicitionaryByCurrCodeType(_winLossCustLst, pCurrCodeType);



                // _dict = _dict.OrderBy(x => x.Key).ToDictionary(x => x.Key, x => x.Value);
                foreach (KeyValuePair<string, List<GetRptOperateWinLossCustResult>> _itemLst in _dict) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);

                    string _wCapitalCurrCode = _itemLst.Value.Where(r => !string.IsNullOrEmpty(r.wCapitalCurrCode)).Select(s => s.wCapitalCurrCode).FirstOrDefault();
                    string _wSettleCurrCode = _itemLst.Value.Where(r => !string.IsNullOrEmpty(r.wSettleCurrCode)).Select(s => s.wSettleCurrCode).FirstOrDefault();

                    if (pCurrCodeType == "C" && !string.IsNullOrEmpty(_wCapitalCurrCode)) {
                        _ws.Cells["A1"].Value = __compGroupName + Lang.txtOperateCustWLReport + "(" + _wCapitalCurrCode + ")";
                        //_ws.Cells["R4"].Value = Lang.global_txtCustomer + "(" + _wCapitalCurrCode + ")";
                        //_ws.Cells["S4"].Value = Lang.global_txtComp + "(" + _wCapitalCurrCode + ")";
                        //_ws.Cells["T4"].Value = Lang.global_txtCommRate + "(" + _wCapitalCurrCode + ")";
                        //_ws.Cells["U4"].Value = Lang.txtRate + Lang.wDiffAmt + "(" + _wCapitalCurrCode + ")";

                    } else if (pCurrCodeType == "S" && !string.IsNullOrEmpty(_wSettleCurrCode)) {
                        _ws.Cells["A1"].Value = __compGroupName + Lang.txtOperateCustWLReport + "(" + _wSettleCurrCode + ")";
                        //_ws.Cells["R4"].Value = Lang.global_txtCustomer + "(" + _wSettleCurrCode + ")";
                        //_ws.Cells["S4"].Value = Lang.global_txtComp + "(" + _wSettleCurrCode + ")";
                        //_ws.Cells["T4"].Value = Lang.global_txtCommRate + "(" + _wSettleCurrCode + ")";
                        //_ws.Cells["U4"].Value = Lang.txtRate + Lang.wDiffAmt + "(" + _wSettleCurrCode + ")";
                    }


                    List<GetRptOperateWinLossCustResult> _lst = _itemLst.Value;
                    #region MyRegion
                    foreach (var item in _lst) {
                        if (item.wRptType == '0') {   // Statistic Remark
                                                      //_ws.Rows[_rowNum - 1].Height = 1000;
                            _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "V" + _rowNum.ToString()).Merged = true;
                            _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightSkyBlue);
                            _ws.Cells["A" + _rowNum.ToString()].Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                            _ws.Cells["A" + _rowNum.ToString()].Value = item.wStatisticRemark;
                        } else if (item.wRptType == 'B') {//Construct Header
                            if (_lst.Where(r => !string.IsNullOrEmpty(r.wRefNo) && r.wIntroducerCode_Display == item.wIntroducerCode_Display).Count() > 0) {
                                _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "V" + _rowNum.ToString()).Merged = true;
                                _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                _ws.Cells["A" + _rowNum.ToString()].Value = String.Format(DbLang.wIntroducer + ": {0} ({1})", item.wIntroducerCode_Display, item.wIntroducerCName);

                            } else {
                                continue;
                            }

                        } else if (item.wRptType == 'D') { // details
                            if (pShowCompWinLoss == "Y" && item.wSort == 1) {
                                foreach (var charV in highlightCells) {
                                    _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightPink);
                                }
                            }
                            _ws.Cells["A" + _rowNumStr].Value = (item.wEndDate == null) ? "" : ((DateTime)item.wEndDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["B" + _rowNumStr].Value = (item.wStartDateTime == null) ? "" : ((DateTime)item.wStartDateTime).ToString("yy-MM-dd HH:mm");
                            _ws.Cells["C" + _rowNumStr].Value = item.wRefNo;

                            //新增場次和局號
                            _ws.Cells["D" + _rowNumStr].Value = item.wSeqNo;
                            _ws.Cells["E" + _rowNumStr].Value = item.wSectionNo;

                            _ws.Cells["F" + _rowNumStr].Value = item.wCompCName;
                            _ws.Cells["G" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["H" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["I" + _rowNumStr].Value = item.wCustCName;
                            _ws.Cells["J" + _rowNumStr].Value = item.wGameSiteName;
                            _ws.Cells["K" + _rowNumStr].Value = item.wCapitalCurrCName;
                            _ws.Cells["L" + _rowNumStr].Value = item.wFxRate;

                            _ws.Cells["M" + _rowNumStr].Value = (item.wCapital == 0) ? 0 : item.wCapital / _sBase;
                            //   _ws.Cells["M" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";需要顯示小數 20170531

                            _ws.Cells["N" + _rowNumStr].Value = item.wRatio;
                            _ws.Cells["N" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            _ws.Cells["O" + _rowNumStr].Value = (item.wRolling == 0) ? 0 : item.wRolling / _sBase;
                            // _ws.Cells["O" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";需要顯示小數 20170531

                            _ws.Cells["P" + _rowNumStr].Value = (item.wWinLoss == 0) ? 0 : item.wWinLoss / _sBase;

                            _ws.Cells["Q" + _rowNumStr].Value = item.wSettleCurrCName;
                            _ws.Cells["R" + _rowNumStr].Value = (item.wRealWinLossHKD == 0) ? 0 : item.wRealWinLossHKD / _sBase;
                            _ws.Cells["S" + _rowNumStr].Value = (item.wRealWinLossHKD_Comp == 0) ? 0 : item.wRealWinLossHKD_Comp / _sBase;
                            _ws.Cells["T" + _rowNumStr].Value = (item.wCommissionDiffHKD_Comp == 0) ? 0 : item.wCommissionDiffHKD_Comp / _sBase;
                            _ws.Cells["U" + _rowNumStr].Value = (item.wExchangeDiffHKD_Comp == 0) ? 0 : item.wExchangeDiffHKD_Comp / _sBase;
                            _ws.Cells["V" + _rowNumStr].Value = item.wCommRate;
                            _ws.Cells["W" + _rowNumStr].Value = item.wRemark ?? "";

                        } else if (item.wRptType == 'S') { //SubTotal
                            if (_lst.Where(r => !string.IsNullOrEmpty(r.wRefNo) && r.wIntroducerCode_Display == item.wIntroducerCode_Display).Count() > 0) {
                                foreach (var charV in "RSTU") {
                                    _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                    _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                                }
                                _ws.Cells.GetSubrange("K" + _rowNum.ToString(), "Q" + _rowNum.ToString()).Merged = true;
                                _ws.Cells["N" + _rowNumStr].Value = String.Format("{0} ({1}) {2}:", item.wIntroducerCode_Display, item.wIntroducerCName, Lang.txtSum);
                                _ws.Cells["N" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

                                _ws.Cells["R" + _rowNumStr].Value = (item.wRealWinLossHKD == 0) ? 0 : (decimal)item.wRealWinLossHKD / _sBase;
                                _ws.Cells["S" + _rowNumStr].Value = (item.wRealWinLossHKD_Comp == 0) ? 0 : (decimal)item.wRealWinLossHKD_Comp / _sBase;
                                _ws.Cells["T" + _rowNumStr].Value = (item.wCommissionDiffHKD_Comp == 0) ? 0 : (decimal)item.wCommissionDiffHKD_Comp / _sBase;
                                _ws.Cells["U" + _rowNumStr].Value = (item.wExchangeDiffHKD_Comp == 0) ? 0 : (decimal)item.wExchangeDiffHKD_Comp / _sBase;

                            } else {
                                continue;

                            }

                        } else if (item.wRptType == 'Z' && ((pCurrCodeType == "C" && !string.IsNullOrEmpty(item.wCapitalCurrCode)) || (pCurrCodeType == "S" && !String.IsNullOrEmpty(item.wSettleCurrCode)) || (pCurrCodeType == "A"))) { //GrandTotal
                            _rowNumStr = _rowNum.ToString();
                            foreach (var charV in borderCells) {
                                _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                            }
                            _ws.Cells["O" + _rowNumStr].Value = Lang.global_txtAll + Lang.txtSum + ":";
                            _ws.Cells["R" + _rowNumStr].Value = (item.wRealWinLossHKD == 0) ? 0 : (decimal)item.wRealWinLossHKD / _sBase;
                            _ws.Cells["S" + _rowNumStr].Value = (item.wRealWinLossHKD_Comp == 0) ? 0 : (decimal)item.wRealWinLossHKD_Comp / _sBase;
                            _ws.Cells["T" + _rowNumStr].Value = (item.wCommissionDiffHKD_Comp == 0) ? 0 : (decimal)item.wCommissionDiffHKD_Comp / _sBase;
                            _ws.Cells["U" + _rowNumStr].Value = (item.wExchangeDiffHKD_Comp == 0) ? 0 : (decimal)item.wExchangeDiffHKD_Comp / _sBase;

                        }
                        _ws.Cells["L" + _rowNumStr].Style.NumberFormat = _ws.Cells["P" + _rowNumStr].Style.NumberFormat = _ws.Cells["R" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["S" + _rowNumStr].Style.NumberFormat = _ws.Cells["T" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["U" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _rowNum++;
                        if (item.wRptType == 'S') _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                        prevAgentCodeIn = item.wAgentCodeIn;
                    }

                    #endregion
                }
                // _rowNum++;
                __excel.Worksheets[0].Delete();
            } else {
                _tempWS.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }
            return _tempWS;
        }

        private Dictionary<string, List<GetRptOperateWinLossCustResult>> GetRptDicitionaryByCurrCodeType(List<GetRptOperateWinLossCustResult> winLossCustLst, string pCurrCodeType) {
            Dictionary<string, List<GetRptOperateWinLossCustResult>> _dict = new Dictionary<string, List<GetRptOperateWinLossCustResult>>();

            if (winLossCustLst.Where(r => r.wRptType == '0').Count() == winLossCustLst.Count() || pCurrCodeType == "A") {
                foreach (GetRptOperateWinLossCustResult _rec in winLossCustLst) {
                    GetRptDictionaryByKey(_dict, _rec, "Sheet");
                }
            } else {
                #region 按貨幣分類
                if (pCurrCodeType == "C") {
                    List<string> _currCodeLis = winLossCustLst.Where(r => !string.IsNullOrEmpty(r.wCapitalCurrCName)).GroupBy(g => g.wCapitalCurrCName).Select(s => s.Key).ToList();
                    foreach (GetRptOperateWinLossCustResult _rec in winLossCustLst) {
                        GetRptDictionaryByKey(_dict, _rec, _rec.wCapitalCurrCName, _currCodeLis);
                    }

                } else if (pCurrCodeType == "S") {
                    List<string> _currCodeLis = winLossCustLst.Where(r => !string.IsNullOrEmpty(r.wSettleCurrCName)).GroupBy(g => g.wSettleCurrCName).Select(s => s.Key).ToList();
                    foreach (GetRptOperateWinLossCustResult _rec in winLossCustLst) {
                        GetRptDictionaryByKey(_dict, _rec, _rec.wSettleCurrCName, _currCodeLis);
                    }

                }
                #endregion

            }
            return _dict;

        }

        private Dictionary<string, List<GetRptOperateWinLossCustResult>> GetRptDictionaryByKey(Dictionary<string, List<GetRptOperateWinLossCustResult>> dict, GetRptOperateWinLossCustResult rec, string key, List<string> currCodeLis = null) {

            if (!string.IsNullOrEmpty(key)) {
                if (dict.ContainsKey(key)) {
                    dict[key].Add(rec);
                } else {
                    dict.Add(key, new List<GetRptOperateWinLossCustResult>() { rec });
                }
            } else {
                foreach (var item in currCodeLis) {
                    if (dict.ContainsKey(item)) {
                        dict[item].Add(rec);
                    } else {
                        dict.Add(item, new List<GetRptOperateWinLossCustResult>() { rec });
                    }
                }

            }

            return dict;
        }


    }
}
