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
    /// 電投客人存卡報表
    /// ExRptCustChipTranTBReport
    /// </summary>
    public class ExRptCustChipTranTBReport : BaseExcelReport, IExcelReport {

        public ExRptCustChipTranTBReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pCustName = "";
            string pLocation = "";
            string pLocationName = "";
            int pCustomerRid = 0;
            string pIsInternal = "N";
            string pIsInternalUse = "N";
            bool pShowUsrId = true;
            string pIsSysTran = "";

            if (__valCollect["pSelectAgentCName"] is string) pAgentCName = __valCollect["pSelectAgentCName"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pTranType"] is string) pTranType = __valCollect["pTranType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCustCName"] is string) pCustName = __valCollect["pCustCName"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pCustomerRid"] is string) int.TryParse(__valCollect["pCustomerRid"].ToString(), out pCustomerRid);
            if (__valCollect["pIsInternal"] is string) pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["pIsInternalUse"] is string) pIsInternalUse = __valCollect["pIsInternalUse"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIsSysTran"] is string) pIsSysTran = __valCollect["pIsSysTran"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptChipTranTBTemp.xlsx";// Server.MapPath("~/ExcelTemplate/RptChipTranBTemp.xlsx");
            var _info = new ReportInfo();
            try {
                string _langType = "rChipTranBReport";

                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
                langDict = new Dictionary<string, string>();
                //AddLangDict
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeCHIPTRANB_Report, _langType));                             // 太陽城存卡報表
                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea));                                           // 地區
                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.global_txtCurrency));                                       // 貨幣
                AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation));                     // 列印地點
                AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.mAgent));                                              // 戶口
                AddLangDict("txtMonetaryUnit", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMonetaryUnit", Lang.txtMonetaryUnit));                           // 金額單位
                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate));                                                      // 日期
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate));                                       // 列印日期
                AddLangDict("txtRecordTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRecordTime", Lang.wCurDateTime));                                  // 記錄時間
                AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.txtCompany));                                          // 公司
                AddLangDict("txtAccountNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccountNo", Lang.wAgentCode));                                      // 戶口號碼
                AddLangDict("txtDepositor", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDepositor", Lang.wDepositor));                                      // 存款人
                AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wRefNo));                                                  // 單號碼
                AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.wTranType));                                                   // 類型
                AddLangDict("txtRedeemable", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRedeemable", Lang.wCashChip, _langType));                          // 現碼
                AddLangDict("txtClubbalance", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtClubbalance", Lang.wCageBalance, _langType));                     // 廳結存
                AddLangDict("txtGroupbalance", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGroupbalance", Lang.txtChipTranCompanyTotalAmount, _langType));  // 集團結存
                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.wRemark));                                             // 備註
                AddLangDict("txtTranDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTranDate", Lang.wInputDate, _langType));                           // 入數日期
                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.wUpdBy));                                                  // 經手人
                AddLangDict("txtSum", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSum", Lang.txtSum));                                                      // 總和
                AddLangDict("txtFrom", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFrom", Lang.txtFr));                                                     // 由
                AddLangDict("txtPreliminary", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPreliminary", Lang.txtPreliminary));                              // 最初
                AddLangDict("txtTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.txtTo));                                                         // 至
                AddLangDict("txtLatest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLatest", Lang.txtLatest));                                             // 最新
                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));                                       // 沒有記錄
                AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All));                                                         // 所有

                if (pCompNo == 0)
                    pCompaniesStr = langDict["txtAll"];
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }
                List<GetRptChipCapitalTranByTypeResult> _lstMain = _info.GetChipCapitalTranByType(pAgentCodeIn, pTranType, pType, pLineGrp, pFDate, pTDate, pCompNo, pCageCodeIn, pAgentCName, pCustName, "", "CA", pCustomerRid, pLocation, pLocationGrp, pIsInternal, "", pIsInternalUse, pIsSysTran, pIncludeInactiveAccount);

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

                _ws.Cells["A1"].Value = __compGroupName + langDict["txtTitle"];
                _ws.Cells["A1"].Value += ("(" + pCompaniesStr + ")");
                _ws.Cells["B3"].Value = pAgentCName;// +((pAgentCodeIn != "") ? ("(" + pAgentCodeIn + ")") : "");
                if (String.IsNullOrEmpty(pAgentCName))
                    _ws.Cells["B3"].Value = langDict["txtAll"];
                _ws.Cells["M2"].Value = __compMainName;
                _ws.Cells["M4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["B4"].Value = langDict["txtFrom"] + " " + ((pFDate == null) ? langDict["txtPreliminary"] : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + langDict["txtTo"] + " " + ((pTDate == null) ? langDict["txtLatest"] : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _ws.Cells["B2"].Value = pLocationName;

                //MultiLang
                _ws.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _ws.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
                _ws.Cells["K2"].Value = langDict["txtPrintLocation"] + ":";
                _ws.Cells["A3"].Value = langDict["txtAccount"] + ":";
                _ws.Cells["K3"].Value = langDict["txtMonetaryUnit"] + ":";
                _ws.Cells["A4"].Value = langDict["txtDate"] + ":";
                _ws.Cells["K4"].Value = langDict["txtPrintDate"] + ":";

                _ws.Cells["A5"].Value = langDict["txtRecordTime"];
                _ws.Cells["B5"].Value = langDict["txtCompany"];

                _ws.Cells["D5"].Value = langDict["txtDepositor"];
                _ws.Cells["E5"].Value = langDict["txtAccountNo"];
                _ws.Cells["F5"].Value = langDict["txtAccount"];
                _ws.Cells["G5"].Value = langDict["txtRefNo"];
                _ws.Cells["H5"].Value = langDict["txtType"];
                _ws.Cells["I5"].Value = langDict["txtRedeemable"];
                _ws.Cells["J5"].Value = langDict["txtClubbalance"];
                _ws.Cells["K5"].Value = langDict["txtGroupbalance"];
                _ws.Cells["L5"].Value = langDict["txtRemark"];
                _ws.Cells["M5"].Value = langDict["txtTranDate"];
                _ws.Cells["N5"].Value = langDict["txtUpdBy"];

                if (_lstMain.Count == 0) {
                    _ws.Cells["A6"].Value = langDict["txtNoRecord"];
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

                    _ws.Cells["E2"].Value = _Curr.Key.wCurrCode;//__wcf.GetCurrCode(pLocation);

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
                        char[] _ALChars = "I".ToCharArray();

                        foreach (var item in _lst) {
                            _ws.Cells["A" + _rowNumStr].Value = item.wCurDateTime.ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["B" + _rowNumStr].Value = item.wCompCName;
                            _ws.Cells["C" + _rowNumStr].Value = item.wTelbCustomerID;
                            _ws.Cells["D" + _rowNumStr].Value = item.wDepositor;
                            _ws.Cells["E" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["F" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["G" + _rowNumStr].Value = item.wRefNo;
                            _ws.Cells["H" + _rowNumStr].Value = item.wTranTypeDesc;
                            _ws.Cells["I" + _rowNumStr].Value = ((item.wCashChip / (decimal)10000) * ((item.wTranType == "CS") ? 1 : -1));
                            _ws.Cells["J" + _rowNumStr].Value = (item.wTotSetAmt_Cash / (decimal)10000 ?? 0).ToString("0.####");
                            _ws.Cells["K" + _rowNumStr].Value = ((item.wGrpTotAmt_Cash ?? 0) / (decimal)10000.0).ToString("0.####");
                            _ws.Cells["L" + _rowNumStr].Value = item.wRemark;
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
                            crr["H"].Value = langDict["txtSum"] + ":";
                            foreach (char _c in _ALChars) {
                                crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                                crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                crr[_c.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }
                            char[] _ALCharsAll = "HI".ToCharArray();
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
