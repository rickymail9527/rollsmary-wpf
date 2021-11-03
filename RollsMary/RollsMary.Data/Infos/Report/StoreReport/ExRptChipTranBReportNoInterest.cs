using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report.Store {

    /// <summary>
    /// 21. 存卡報表
    /// Export21ChipTranBReport
    /// </summary>
    public class ExRptChipTranBReportNoInterest : BaseExcelReport, IExcelReport {

        public ExRptChipTranBReportNoInterest(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pCustName = "";
            string pLocation = "";
            string pLocationName = "";
            string pIsInternal = "N";
            string pDepositor = "";
            string pIsInternalUse = "N";
            bool pShowUsrId = true;
            string pIsSysTran = "";

            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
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
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pIsInternal"] is string) pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["pDepositor"] is string) pDepositor = __valCollect["pDepositor"].ToString();
            if (__valCollect["pIsInternalUse"] is string) pIsInternalUse = __valCollect["pIsInternalUse"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIsSysTran"] is string) pIsSysTran = __valCollect["pIsSysTran"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\RptChipTranBTemp.xlsx";// Server.MapPath("~/ExcelTemplate/RptChipTranBTemp.xlsx");
            var _info = new ReportInfo();
            try {
                string _langType = "rChipTranBReport";
                List<GetLookUpLangResult> _lookUpLangLst = _info.GetLookUpLang("", "", pLangCode);

                //AddLookUpLangDict
                lookUplangDict = new Dictionary<string, string>();
                foreach (GetLookUpLangResult _rec in _lookUpLangLst.Where(q => q.wType == "TT_COMPANY")) {
                    AddLookUpLangDict("TT_COMPANY_" + _rec.wCode, _rec.wTitle);
                }
                AddLookUpLangDict("TT_LOCATION", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "TT_LOCATION", pLocation, pLangCode, pLocation));
                AddLookUpLangDict("COMPANY_GRPNAME", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "COMPANY_GRPNAME", "", pLangCode, __compGroupName));
                AddLookUpLangDict("FORMAT_AGENTCODE", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "FORMAT_AGENTCODE", "groupno", pLangCode, Lang.txtGroup));
                AddLookUpLangDict("CHIP_TRANTYPE_CS", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "CHIP_TRANTYPE", "CS", pLangCode, Lang.typeChipTran_CS));
                AddLookUpLangDict("CHIP_TRANTYPE_CR", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "CHIP_TRANTYPE", "CR", pLangCode, Lang.typeChipTran_CR));
                AddLookUpLangDict("ROLL_UNIT", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "ROLL_UNIT", "10K", pLangCode, Lang.global_txtTenk));
                //----------------------------------------------------------------------------------------------------------------------------------------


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
                AddLangDict("txtDepositor", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDepositor", Lang.global_txtDepositor));                                      // 存款人
                AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wRefNo));                                                  // 單號碼
                AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.wTranType));                                                   // 類型
                AddLangDict("txtRedeemable", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRedeemable", Lang.wCashChip, _langType));                          // 現碼
                AddLangDict("txtClubbalance", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtClubbalance", Lang.wCageBalance, _langType));                     // 廳結存
                AddLangDict("txtGroupbalance", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGroupbalance", Lang.txtChipTranCompanyTotalAmount, _langType));  // 集團結存
                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.wRemark));                                             // 備註
                AddLangDict("txtSysRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSysRemark", Lang.wSysRemark));                                             // 內部備註
                AddLangDict("txtTranDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTranDate", Lang.wInputDate, _langType));                           // 入數日期
                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.wUpdBy));                                                  // 經手人
                AddLangDict("txtSum", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSum", Lang.txtSum));                                                      // 總和
                AddLangDict("txtFrom", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFrom", Lang.txtFr));                                                     // 由
                AddLangDict("txtPreliminary", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPreliminary", Lang.txtPreliminary));                              // 最初
                AddLangDict("txtTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.txtTo));                                                         // 至
                AddLangDict("txtLatest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLatest", Lang.txtLatest));                                             // 最新
                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));                                       // 沒有記錄
                AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All));                                                         // 所有
                AddLangDict("txtYes", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtYes", Lang.txtStatusYes));                                                //是
                AddLangDict("txtNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtNo", Lang.global_txtNo));                                                 //否
                AddLangDict("txtIsSystemProcess", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIsSystemProcess", Lang.global_txtIsSystemProcess));           //系統操作

                if (pCompNo == 0)
                    pCompaniesStr = langDict["txtAll"];
                else {

                    //string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    // var _rt = new RequestModels.Report.GetCompNameList_ByCompNoListRt();
                    var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                    _rt.pCageCodeIn = pCageCodeIn.ToString();
                    _rt.pLang = pLangCode;
                    string _companiesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }


                List<GetRptChipCapitalTranByTypeNoInterestResult> _lstMain = _info.GetRptChipCapitalTranByTypeNoInterest(pAgentCodeIn, pTranType, pType, pLineGrp, pFDate, pTDate, pCompNo, pCageCodeIn, pAgentCName, pCustName, "", "CA", 0, pLocation, pLocationGrp, pIsInternal, pDepositor, pIsInternalUse, pIsSysTran, pIncludeInactiveAccount).Where(q => q.wCurrCode == pCurrCode || pCurrCode == "").ToList();

                if (!__isMacauTime && _lstMain.Count() > 0) {
                    foreach (GetRptChipCapitalTranByTypeNoInterestResult _rec in _lstMain) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                    }
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //存卡報表

                _ws.Cells["A1"].Value = lookUplangDict["COMPANY_GRPNAME"] + langDict["txtTitle"];
                _ws.Cells["A1"].Value += ("(" + pCompaniesStr + ")");
                _ws.Cells["B3"].Value = pAgentCName;// +((pAgentCodeIn != "") ? ("(" + pAgentCodeIn + ")") : "");
                if (String.IsNullOrEmpty(pAgentCName))
                    _ws.Cells["B3"].Value = langDict["txtAll"];
                _ws.Cells["L2"].Value = lookUplangDict["TT_COMPANY_" + __compMainNo.ToString()];  //__compMainName;
                _ws.Cells["L4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["B4"].Value = ((pFDate == null) ? langDict["txtPreliminary"] : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + langDict["txtTo"] + " " + ((pTDate == null) ? langDict["txtLatest"] : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _ws.Cells["B2"].Value = lookUplangDict["TT_LOCATION"];  // pLocationName;
                _ws.Cells["I2"].Value = pDepositor;

                //MultiLang
                _ws.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _ws.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
                _ws.Cells["H2"].Value = langDict["txtDepositor"] + ":";
                _ws.Cells["K2"].Value = langDict["txtPrintLocation"] + ":";
                _ws.Cells["A3"].Value = langDict["txtAccount"] + ":";
                _ws.Cells["K3"].Value = langDict["txtMonetaryUnit"] + ":";
                _ws.Cells["A4"].Value = langDict["txtDate"] + ":";
                _ws.Cells["K4"].Value = langDict["txtPrintDate"] + ":";

                _ws.Cells["A5"].Value = langDict["txtRecordTime"];
                _ws.Cells["B5"].Value = langDict["txtCompany"];
                _ws.Cells["C5"].Value = langDict["txtAccountNo"];
                _ws.Cells["D5"].Value = langDict["txtAccount"];
                _ws.Cells["E5"].Value = langDict["txtDepositor"];
                _ws.Cells["F5"].Value = langDict["txtRefNo"];
                _ws.Cells["G5"].Value = langDict["txtType"];
                //_ws.Cells["H2"].Value = langDict["txtDepositor"];
                _ws.Cells["H5"].Value = langDict["txtRedeemable"];
                _ws.Cells["I5"].Value = langDict["txtClubbalance"];
                _ws.Cells["J5"].Value = langDict["txtGroupbalance"];
                _ws.Cells["L5"].Value = langDict["txtRemark"];
                _ws.Cells["M3"].Value = lookUplangDict["ROLL_UNIT"];
                _ws.Cells["M5"].Value = langDict["txtSysRemark"];
                _ws.Cells["N5"].Value = langDict["txtTranDate"];
                _ws.Cells["O5"].Value = langDict["txtUpdBy"];
                _ws.Cells["K5"].Value = langDict["txtIsSystemProcess"];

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

                    List<GetRptChipCapitalTranByTypeNoInterestResult> _lst = _lstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                    if (_lst.Count() > 0) {
                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();
                        char[] _ALChars = "H".ToCharArray();

                        foreach (var item in _lst) {
                            _ws.Cells["A" + _rowNumStr].Value = item.wCurDateTime.ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["B" + _rowNumStr].Value = lookUplangDict["TT_COMPANY_" + item.wCompNo.ToString()];       // item.wCompCName;
                                                                                                                               // if (pLangCode == "ko-KR")                                 
                                                                                                                               //     _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display.Replace("組", lookUplangDict["FORMAT_AGENTCODE"]);
                                                                                                                               // else
                            _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;

                            _ws.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["E" + _rowNumStr].Value = item.wDepositor;
                            _ws.Cells["F" + _rowNumStr].Value = item.wRefNo;
                            _ws.Cells["G" + _rowNumStr].Value = item.wTranType == "CS" ? lookUplangDict["CHIP_TRANTYPE_CS"] : lookUplangDict["CHIP_TRANTYPE_CR"];
                            _ws.Cells["H" + _rowNumStr].Value = ((item.wCashChip / (decimal)10000) * ((item.wTranType == "CS") ? 1 : -1));
                            _ws.Cells["I" + _rowNumStr].Value = (item.wTotSetAmt_Cash / (decimal)10000 ?? 0).ToString("0.######");
                            _ws.Cells["J" + _rowNumStr].Value = ((item.wGrpTotAmt_Cash ?? 0) / (decimal)10000.0).ToString("0.######");
                            _ws.Cells["L" + _rowNumStr].Value = item.wRemark;
                            _ws.Cells["M" + _rowNumStr].Value = item.wSysRemark;
                            _ws.Cells["N" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                            _ws.Cells["O" + _rowNumStr].Value = pShowUsrId ? item.wUsrId : item.wUserName;
                            if (item.wIsSysTran == "Y")
                                _ws.Cells["K" + _rowNumStr].Value = langDict["txtYes"];
                            else
                                _ws.Cells["K" + _rowNumStr].Value = langDict["txtNo"];

                            foreach (char _c in _ALChars) {
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0#####;-#,##0.0#####";
                                _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }

                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                        int _endRow = _rowNum;
                        if (_endRow > 0) {
                            CellRange crr = _ws.Rows[_endRow - 1].Cells;
                            crr["G"].Value = langDict["txtSum"] + ":";
                            foreach (char _c in _ALChars) {
                                crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                                crr[_c.ToString()].Style.NumberFormat = "#,##0.0#####;-#,##0.0#####";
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
