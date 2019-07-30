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
    /// 20.存碼現況總數列表 (凍M卡)
    /// Export20ChipStore2_F
    /// </summary>
    public class ExRptChipStore2F : BaseExcelReport, IExcelReport {

        public ExRptChipStore2F(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string _pIsInternal = "N";// 已經無用
            string _pSubAgentChecked = "N";
            string _pHaveInterestAcctOnly = "N";
            string _pDayIssueInterest = "";
            string pLocation = "";
            string pLocationName = "";
            int pCustomerRid = 0;
            if (__valCollect["pIsInternal"] is string) _pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pDayIssueInterest"] is string) _pDayIssueInterest = __valCollect["pDayIssueInterest"].ToString();
            if (__valCollect["pCompanies"] is string) pCompaniesStr = __valCollect["pCompanies"].ToString();
            if (__valCollect["pSubAgentChecked"] is string) _pSubAgentChecked = __valCollect["pSubAgentChecked"].ToString();
            if (__valCollect["pHaveInterestAcctOnly"] is string) _pHaveInterestAcctOnly = __valCollect["pHaveInterestAcctOnly"].ToString();
            if (__valCollect["pCustomerRid"] is string) int.TryParse(__valCollect["pCustomerRid"].ToString(), out pCustomerRid);
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pIsShowComp_F"] is string) pIsShowComp_F = __valCollect["pIsShowComp_F"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            pIsShowComp_F = pIsShowComp_F == "Y" ? "N" : "Y";

            string _templatePath = __currDirectory + "ExcelTemplate\\RptChipStore2_F.xlsx";// Server.MapPath("~/ExcelTemplate/RptChipStore2_F.xlsx");
            var _info = new ReportInfo();

            string _langType = "rChipStore2";
            List<GetRptLangResult> _langList = _info.GetRptLang(pLangCode, _langType);
            langDict = new Dictionary<string, string>();

            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langList, pLangCode, "txtTitle", Lang.typeCHIPSTORE2RPT_Report, _langType));                           // 存碼現況總數表
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langList, pLangCode, "txtLocation", Lang.txtArea));                                           // 地區
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langList, pLangCode, "txtCurrCode", Lang.global_txtCurrency));                                       // 貨幣
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langList, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation));                     // 列印地點
            AddLangDict("txtDate", _info.GetRptTranslatedCode(_langList, pLangCode, "txtDate", Lang.wDate));                                                      // 日期
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langList, pLangCode, "txtPrintDate", Lang.txtPrintDate));                                       // 列印日期
            AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langList, pLangCode, "txtCompany", Lang.txtCompany));                                          // 公司
            AddLangDict("txtType", _info.GetRptTranslatedCode(_langList, pLangCode, "txtType", Lang.wTranType));                                                   // 類型
            AddLangDict("txtAccWithInterest", _info.GetRptTranslatedCode(_langList, pLangCode, "txtAccWithInterest", Lang.txtHaveInterestAcctOnly, _langType));  // 只顯示收息戶口
            AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langList, pLangCode, "txtAgentCode", Lang.global_txtAgentCode));                                    // 代理號碼
            AddLangDict("txtAgentName", _info.GetRptTranslatedCode(_langList, pLangCode, "txtAgentName", Lang.txtAgentName));                                    // 代理名稱
            AddLangDict("txtCompanyName", _info.GetRptTranslatedCode(_langList, pLangCode, "txtCompanyName", Lang.txtCompName));                                   // 公司名稱
            AddLangDict("txtPlace", _info.GetRptTranslatedCode(_langList, pLangCode, "txtPlace", Lang.txtPlace));                                                   // 場館名稱
            AddLangDict("txtTotalDeposite10k", _info.GetRptTranslatedCode(_langList, pLangCode, "txtTotalDeposite10k", Lang.txtTotalDeposite10k));               // 總存碼(萬)
            AddLangDict("txtChipTotal", _info.GetRptTranslatedCode(_langList, pLangCode, "txtChipTotal", Lang.txtChipTotal));                                    // 存碼總和
            AddLangDict("txtTo", _info.GetRptTranslatedCode(_langList, pLangCode, "txtTo", Lang.txtTo));                                                         // 至
            AddLangDict("txtLatest", _info.GetRptTranslatedCode(_langList, pLangCode, "txtLatest", Lang.txtLatest));                                             // 最新
            AddLangDict("txtBefore", _info.GetRptTranslatedCode(_langList, pLangCode, "txtBefore", Lang.txtBefore));                                             // 之前
            AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langList, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));                                       // 沒有記錄
            AddLangDict("txtIOUNo", _info.GetRptTranslatedCode(_langList, pLangCode, "txtIOUNo", Lang.txtIOUNo, _langType));                                     // 借貸單No
            AddLangDict("txtIOUAgentCode", _info.GetRptTranslatedCode(_langList, pLangCode, "txtIOUAgentCode", Lang.txtRptIOUAgentCode, _langType));             // 借貸單代理號碼
            AddLangDict("txtIOUAgentName", _info.GetRptTranslatedCode(_langList, pLangCode, "txtIOUAgentName", Lang.txtRptIOUAgentName, _langType));             // 借貸單代理名稱


            switch (pSearchType) {
                case "FI":
                    AddLangDict("CapitalTranTypeF", _info.GetRptTranslatedCode(_langList, pLangCode, "CapitalTranTypeFI", Lang.txtFMSCard_I));                        // 凍M存卡(面數)
                    break;
                case "FY":
                    AddLangDict("CapitalTranTypeF", _info.GetRptTranslatedCode(_langList, pLangCode, "CapitalTranTypeFY", Lang.txtFMSCard_Y));                        // 凍M存卡(營運)
                    break;
                case "FF":
                    AddLangDict("CapitalTranTypeF", _info.GetRptTranslatedCode(_langList, pLangCode, "CapitalTranTypeFF", Lang.txtFMSCard_F));                        // 凍M存卡(海外)
                    break;
                default:
                    AddLangDict("CapitalTranTypeF", _info.GetRptTranslatedCode(_langList, pLangCode, "CapitalTranTypeF", Lang.txtFMSCard_I));                        // 凍M存卡(面數)
                    break;
            }


            AddLangDict("txtPlace", _info.GetRptTranslatedCode(_langList, pLangCode, "txtPlace", Lang.txtPlace));                        // 場館
            AddLangDict("txt10K", _info.GetRptTranslatedCode(_langList, pLangCode, "txt10K", Lang.global_txtTenk));            // 10K

            List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                                                q.wType == "TT_CAGE" ||
                                                                                                                q.wType == "TT_LOCATION" ||
                                                                                                                q.wType == "TT_LINEGRP" ||
                                                                                                                q.wType == "TT_COMPANY_GRP" ||
                                                                                                                q.wType == "TT_TRAN_TYPE" ||
                                                                                                                q.wType == "TT_ROLLSOURCE" ||
                                                                                                                q.wType == "GLOBAL").ToList();


            try {
                List<GetRptChipTranSumResult> _lstMain = _info.GetRptChipTranSum(pCompNo, pCageCodeIn, pAgentCodeIn, pFDate, pSearchType, pLineGrp, _pDayIssueInterest, _pIsInternal, _pSubAgentChecked, _pHaveInterestAcctOnly, pCustomerRid, pLocation, pLocationGrp,
                    Convert.ToChar(pIsShowComp_F), pIncludeInactiveAccount).ToList();

                foreach (GetRptChipTranSumResult _r in _lstMain) {
                    _r.wType = langDict["CapitalTranTypeF"];
                    //if (!__isMacauTime) {
                    //    if (_r.wCurDateTime != null) {
                    //        _r.wCurDateTime = ((DateTime)_r.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                    //        ((DateTime)_r.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wCurDateTime)) ? 1 : 0);
                    //    }
                    //}
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //存碼現況總數表
                __compGroupName = _lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").Select(s => s.wTitle).FirstOrDefault() ?? __compGroupName;

                _ws.Cells["A1"].Value = __compGroupName + langDict["txtTitle"];
                _ws.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _ws.Cells["A3"].Value = langDict["txtCompany"] + ":";
                _ws.Cells["A4"].Value = langDict["txtDate"] + ":";
                _ws.Cells["A5"].Value = langDict["txtType"] + ":";

                _ws.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
                _ws.Cells["H3"].Value = langDict["txtAccWithInterest"] + ":";
                _ws.Cells["H4"].Value = langDict["txtPrintLocation"] + ":";
                _ws.Cells["H5"].Value = langDict["txtPrintDate"] + ":";
                _ws.Cells["A6"].Value = langDict["txtAgentCode"];
                _ws.Cells["B6"].Value = langDict["txtAgentName"];
                //_ws.Cells["C6"].Value = langDict["txtCompanyName"];
                _ws.Cells["C6"].Value = langDict["txtPlace"];
                _ws.Cells["D6"].Value = langDict["txtType"];
                _ws.Cells["F6"].Value = langDict["txtIOUNo"];
                _ws.Cells["G6"].Value = langDict["txtIOUAgentCode"];
                _ws.Cells["H6"].Value = langDict["txtIOUAgentName"];
                _ws.Cells["I6"].Value = langDict["txtTotalDeposite10k"];

                //if (String.IsNullOrEmpty(pCompaniesStr)) {
                //    _ws.Cells.GetSubrange("B2", "E2").Merged = true;
                //    _ws.Cells["B3"].Value = _info.GetAllCompanyName();
                //} else
                //    _ws.Cells["B3"].Value = pCompaniesStr;

                var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                _rt.pCageCodeIn = pCageCodeIn;
                _rt.pLang = pLangCode;
                pCompaniesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;
                _ws.Cells["B3"].Value = pCompaniesStr;
                if (pFDate != null)
                    _ws.Cells["B4"].Value = langDict["txtTo"] + " " + ((pFDate == null) ? langDict["txtLatest"] : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + langDict["txtBefore"];
                else
                    _ws.Cells["B4"].Value = __localDateTimeNow.Date.ToString(ConstantString.STR_DATEMINUTE);
                //

                _ws.Cells["B5"].Value = langDict["CapitalTranTypeF"];



                _ws.Cells["I4"].Value = __compMainName;
                _ws.Cells["I5"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["I3"].Value = _pHaveInterestAcctOnly;
                //_ws.Cells["B2"].Value = pLocationName;
                _ws.Cells["B2"].Value = _info.GetLookUpLang("TT_LOCATION", pLocation, pLangCode).FirstOrDefault().wTitle;

                if (_lstMain.Count == 0) {
                    _ws.Cells["A7"].Value = langDict["txtNoRecord"];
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

                    _ws.Cells["E2"].Value = _Curr.Key.wCurrCode;// __wcf.GetCurrCode(pLocation);

                    _CurWorksheets++;
                }

                //reset sheet
                _CurWorksheets = 0;
                foreach (var _Curr in _Currlst) {
                    int startRow = 7;

                    _ws = __excel.Worksheets[_CurWorksheets];

                    List<GetRptChipTranSumResult> _lst = _lstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                    if (_lst.Count() > 0) {
                        string _rowId;
                        string _tmpAgentCodeIn = "";
                        decimal _subTotal = 0;
                        char[] _ALChars = "ABCDEFGHI".ToCharArray();
                        foreach (var item in _lst) {
                            if (_tmpAgentCodeIn != "" && _tmpAgentCodeIn != item.wAgentCodeIn) {
                                _rowId = startRow.ToString();
                                _ws.Cells["I" + _rowId].Value = _subTotal;
                                _ws.Cells["I" + _rowId].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                _ws.Cells["I" + _rowId].Style.FillPattern.SetSolid(Color.YellowGreen);
                                startRow++;
                                _subTotal = 0;
                            }
                            _rowId = startRow.ToString();
                            if (_tmpAgentCodeIn != item.wAgentCodeIn) {
                                _ws.Cells["A" + _rowId].Value = item.wAgentCode_Display;
                                _ws.Cells["B" + _rowId].Value = item.wAgentName;
                                _tmpAgentCodeIn = item.wAgentCodeIn;
                            }
                            //_ws.Cells["C" + _rowId].Value = item.wCompName;
                            _ws.Cells["C" + _rowId].Value = (_lookupLangList.Where(q => q.wType == "TT_CAGE" && q.wCode == item.wCageCodeIn).Select(s => s.wTitle).FirstOrDefault() ?? item.wCageCName);
                            _ws.Cells["D" + _rowId].Value = item.wType;
                            //20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
                            _ws.Cells["E" + _rowId].Value = item.wCurDateTime.Replace("-", "/");

                            _ws.Cells["F" + _rowId].Value = item.wIOURefNo;
                            _ws.Cells["G" + _rowId].Value = item.wIOUAgentCode_Display;
                            _ws.Cells["H" + _rowId].Value = item.wIOUAgentName;
                            _ws.Cells["I" + _rowId].Value = item.wTranAmt;
                            _subTotal = _subTotal + item.wTranAmt;
                            foreach (var row in _ALChars) {
                                _rowId = startRow.ToString();
                                _ws.Cells[row + _rowId].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            }

                            startRow++;
                        }
                        // last SubTotal
                        _rowId = startRow.ToString();
                        _ws.Cells["I" + _rowId].Value = _subTotal;
                        _ws.Cells["I" + _rowId].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells["I" + _rowId].Style.FillPattern.SetSolid(Color.YellowGreen);
                        startRow++;
                        _subTotal = 0;

                        // Grand Total
                        for (int i = 0; i < 9; i++) {
                            _ws.Cells[startRow - 1, i].Style.FillPattern.SetSolid(Color.LightGray);
                            _ws.Cells[startRow - 1, i].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                        decimal Total = _lst.Sum(q => q.wTranAmt);
                        _ws.Cells["H" + startRow.ToString()].Value = langDict["txtTotalDeposite10k"];
                        _ws.Cells["I" + startRow.ToString()].Value = String.Format("{0:0.####}", Total) + langDict["txt10K"];
                    }

                    _CurWorksheets++;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
