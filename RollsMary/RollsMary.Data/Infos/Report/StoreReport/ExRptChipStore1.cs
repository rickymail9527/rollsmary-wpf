using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.Store {

    /// <summary>
    /// 23. c (rpt link)
    /// Export23AtRptChipStore1
    /// </summary>
    public class ExRptChipStore1 : BaseExcelReport, IExcelReport {

        public ExRptChipStore1(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentCode = "";
            string _pIsInternal = "F";
            string pLocation = "";
            string pLocationName = "";
            int pCustomerRid = 0;
            pCompNo = 0;
            pCompaniesStr = "";
            bool pShowUsrId = true;
            string pIsSysTran = "";
            string pIsInternalRemark = "";
            string pShowPJHold = "N";
            string pShowStoreHoldM = "N";

            if (__valCollect["pIsInternal"] is string) _pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pVoucherNo"] is string) pRefNo = __valCollect["pVoucherNo"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pCustomerRid"] is string) int.TryParse(__valCollect["pCustomerRid"].ToString(), out pCustomerRid);
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIsSysTran"] is string) pIsSysTran = "Y";
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pIsInternalRemark"] is string) pIsInternalRemark = __valCollect["pIsInternalRemark"].ToString();
            if (__valCollect["pShowPJHold"] is string) pShowPJHold = __valCollect["pShowPJHold"].ToString();
            if (__valCollect["pShowStoreHoldM"] is string) pShowStoreHoldM = __valCollect["pShowStoreHoldM"].ToString();

            var _info = new ReportInfo();
            try {

                //List<GetRptLangResult>

                //string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);//舊版和列印都沒有，pCompNo也沒傳，所以不賦值
                //if (_companiesStr != null)
                //    pCompaniesStr = _companiesStr;

                string _langType = "rChipStore1";
                List<GetRptLangResult> __langList = _info.GetRptLang(pLangCode, _langType);
                langDict = new Dictionary<string, string>();
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(__langList, pLangCode, "txtTitle", Lang.typeCHIPSTORE1RPT_Report, _langType));                 // 存碼細報表
                AddLangDict("txtLocation", _info.GetRptTranslatedCode(__langList, pLangCode, "txtLocation", Lang.txtArea));                                 // 地區
                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(__langList, pLangCode, "txtCurrCode", Lang.global_txtCurrency));                             // 貨幣
                AddLangDict("txtDate", _info.GetRptTranslatedCode(__langList, pLangCode, "txtDate", Lang.wDate));                                            // 日期
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(__langList, pLangCode, "txtPrintDate", Lang.txtPrintDate));                             // 列印日期
                AddLangDict("txtType", _info.GetRptTranslatedCode(__langList, pLangCode, "txtType", Lang.wTranType));                                         // 類型
                AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(__langList, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation));           // 列印地點
                AddLangDict("txtAgent", _info.GetRptTranslatedCode(__langList, pLangCode, "txtAgent", Lang.txtAgent));                                      // 代理
                AddLangDict("txtPage", _info.GetRptTranslatedCode(__langList, pLangCode, "txtPage", Lang.wPrtPage));                                      // 頁數
                AddLangDict("txtTime", _info.GetRptTranslatedCode(__langList, pLangCode, "txtTime", Lang.wDateTime));                                       // 時間
                AddLangDict("txtCompany", _info.GetRptTranslatedCode(__langList, pLangCode, "txtCompany", Lang.txtCompany));                                // 公司        
                AddLangDict("txtRefNo", _info.GetRptTranslatedCode(__langList, pLangCode, "txtRefNo", Lang.wRefNo));                                        // 單號碼
                AddLangDict("txtDeposit", _info.GetRptTranslatedCode(__langList, pLangCode, "txtDeposit", Lang.txtRptDeposit, _langType));                  // 存(萬)
                AddLangDict("txtWithdraw", _info.GetRptTranslatedCode(__langList, pLangCode, "txtWithdraw", Lang.txtRptWithdraw, _langType));               // 提(萬)
                AddLangDict("txtBalance", _info.GetRptTranslatedCode(__langList, pLangCode, "txtBalance", Lang.wCashChip_ToNew_Tenk, _langType));                  // 結存(萬)
                AddLangDict("txtCustomer", _info.GetRptTranslatedCode(__langList, pLangCode, "txtCustomer", Lang.txtCustomer));                             // 客人
                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(__langList, pLangCode, "txtUpdBy", Lang.wUpdBy));                                        // 經手人
                AddLangDict("txtRemark", _info.GetRptTranslatedCode(__langList, pLangCode, "txtRemark", Lang.wRemark));                                   // 備註
                AddLangDict("GrpChip", _info.GetRptTranslatedCode(__langList, pLangCode, "GrpChip", Lang.global_txtChipTranTypeI));                                         // 存單
                AddLangDict("GrpChipB", _info.GetRptTranslatedCode(__langList, pLangCode, "GrpChipB", Lang.txtChipTranTypeB));                                      // 存卡
                AddLangDict("CapitalTranMDtl", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranMDtl", Lang.txtMSOrder));                // 月息存單
                AddLangDict("CapitalTranTypeY", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeY", Lang.txtCapitalTranTypeY));              // 食貨存卡
                AddLangDict("CapitalTranTypeS", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeS", Lang.txtHSCard));              // 股本存卡
                AddLangDict("CapitalTranTypeH", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeH", Lang.typeCAPITALTRAN_H_DTL_Core));              // 凍結存款單
                AddLangDict("CapitalTranTypeO", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeO", Lang.txtCapitalTranO));              // 營運卡
                AddLangDict("CustChipTranTypeTB", _info.GetRptTranslatedCode(__langList, pLangCode, "CustChipTranTypeTB", Lang.txtCustChipTranTypeTB));        // 電投客人存卡
                AddLangDict("CapitalTranTypeG", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeG", Lang.txtGMCard));        // 團M存卡
                AddLangDict("CapitalTranTypeF", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeF", Lang.txtFMSCard));              // 凍M存卡
                AddLangDict("txtFrom", _info.GetRptTranslatedCode(__langList, pLangCode, "txtFrom", Lang.txtFr));                                           // 由
                AddLangDict("txtPreliminary", _info.GetRptTranslatedCode(__langList, pLangCode, "txtPreliminary", Lang.txtPreliminary));                    // 最初
                AddLangDict("txtTo", _info.GetRptTranslatedCode(__langList, pLangCode, "txtTo", Lang.txtTo));                                               // 至
                AddLangDict("txtLatest", _info.GetRptTranslatedCode(__langList, pLangCode, "txtLatest", Lang.txtLatest));                                   // 最新
                AddLangDict("txtChipTotal", _info.GetRptTranslatedCode(__langList, pLangCode, "txtChipTotal", Lang.txtChipTotal));                          // 存碼總和
                AddLangDict("txtAll", _info.GetRptTranslatedCode(__langList, pLangCode, "txtAll", Lang.txtAll));
                AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(__langList, pLangCode, "txtSelectAll", Lang.global_txtSelectAll));
                AddLangDict("txtSuffix10K", _info.GetRptTranslatedCode(__langList, pLangCode, "txtSuffix10K", Lang.global_txtTenk));            // 10K
                AddLangDict("txtYes", _info.GetRptTranslatedCode(__langList, pLangCode, "txtYes", Lang.txtStatusYes));                                                //是
                AddLangDict("txtnot", _info.GetRptTranslatedCode(__langList, pLangCode, "txtnot", Lang.global_txtNo));                                                    //否
                AddLangDict("txtIsSystemProcess", _info.GetRptTranslatedCode(__langList, pLangCode, "txtIsSystemProcess", Lang.global_txtIsSystemProcess));           //系統操作
                AddLangDict("txtSysRemark", _info.GetRptTranslatedCode(__langList, pLangCode, "txtSysRemark", Lang.txtSysRemark));           //內部備註

                List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMP" ||
                                                                                                                q.wType == "TT_CAGE" ||
                                                                                                                q.wType == "TT_LOCATION" ||
                                                                                                                q.wType == "TT_LINEGRP" ||
                                                                                                                q.wType == "TT_COMPANY_GRP" ||
                                                                                                                q.wType == "GLOBAL").ToList();


                string _prevAgentCode = "";
                string _prevAgentName = "";

                // List<spqGetRptChipTran2Result> _TranDataLstMain = __wcf.GetRptChipTran2(pType, pCompNo, pFAgentCode, pTAgentCode, pFDate, pTDate, pSearchType, pLineGrp, _pIsInternal, pLocation, pLocationGrp).OrderBy(c => c.wAgentCode).ToList();
                List<GetRptChipTranDtlResult> _TranDataLstMain = _info.GetRptChipTranDtl(pCompNo, pAgentCodeIn, pFDate, pTDate, pSearchType, pLineGrp, pRefNo, _pIsInternal, pLocation, pCustomerRid, pIsSysTran, pIncludeInactiveAccount, "zh-TW", pShowPJHold, pShowStoreHoldM).OrderBy(c => c.wAgentCode).ToList();
                if (_TranDataLstMain.Count() > 0) {
                    foreach (GetRptChipTranDtlResult _r in _TranDataLstMain) {
                        _r.wUpUserName = (_r.wRptType == "D" ? _r.wUpUserName : Lang.txtSystem);

                        _r.wTranTypeDesc = (_r.wRptType == "B") ? Lang.txtBFAmount + ":" : (_r.wRptType == "D") ? "" : (_r.wRptType == "S") ? Lang.global_txtBalance + ":" : "";
                        /* Disabled for OP#21374 Bug: 存卡細數報表顯示
                        if (_prevAgentCode == _r.wAgentCode)
                            _r.wAgentCode = "";
                        else
                            _prevAgentCode = _r.wAgentCode;

                        if (_prevAgentName == _r.wAgentName)
                            _r.wAgentName = "";
                        else
                            _prevAgentName = _r.wAgentName;
                        */
                        if (!__isMacauTime) {
                            if (_r.wTranDate != null) {
                                _r.wTranDate = ((DateTime)_r.wTranDate).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_r.wTranDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wTranDate)) ? 1 : 0);
                            }
                        }
                    }
                }

                string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);

                string _Path = __currDirectory + "ExcelTemplate\\AtRptChipTran2Temp.xlsx";// Server.MapPath("~/ExcelTemplate/AtRptChipTran2Temp.xlsx");
                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _sheet = __excel.Worksheets[0];
                //存碼細數表
                __compGroupName = _lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").Select(s => s.wTitle).FirstOrDefault() ?? __compGroupName;
                _sheet.Cells["A1"].Value = __compGroupName + langDict["txtTitle"]; //Lang.typeCHIPSTORE1RPT_Report;
                _sheet.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _sheet.Cells["A3"].Value = langDict["txtDate"] + ":";
                _sheet.Cells["A4"].Value = langDict["txtType"] + ":";
                _sheet.Cells["A5"].Value = langDict["txtCompany"] + ":";
                _sheet.Cells["A6"].Value = langDict["txtAgent"] + ":";
                _sheet.Cells["C2"].Value = langDict["txtCurrCode"] + ":";
                _sheet.Cells["H2"].Value = langDict["txtPrintDate"] + ":";
                _sheet.Cells["H3"].Value = langDict["txtPrintLocation"] + ":";

                _sheet.Cells["A8"].Value = langDict["txtDate"];
                _sheet.Cells["B8"].Value = langDict["txtTime"];
                _sheet.Cells["C8"].Value = langDict["txtRefNo"];
                _sheet.Cells["D8"].Value = langDict["txtDeposit"];
                _sheet.Cells["E8"].Value = langDict["txtWithdraw"];
                _sheet.Cells["F8"].Value = langDict["txtBalance"];
                _sheet.Cells["G8"].Value = langDict["txtCustomer"];
                _sheet.Cells["I8"].Value = langDict["txtUpdBy"];
                _sheet.Cells["J8"].Value = langDict["txtRemark"];
                if (pIsInternalRemark == "Y")
                    _sheet.Cells["K8"].Value = langDict["txtSysRemark"];
                _sheet.Cells["H8"].Value = langDict["txtIsSystemProcess"];


                //_sheet.Cells["B2"].Value = pLocationName;
                _sheet.Cells["B2"].Value = _info.GetLookUpLang("TT_LOCATION", pLocation, pLangCode).FirstOrDefault().wTitle;
                //_sheet.Cells["B3"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));

                _sheet.Cells["B3"].Value = langDict["txtFrom"] + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + langDict["txtTo"] + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                //_sheet.Cells["B4"].Value = pSearchType == "I" ? Lang.global_txtChipTranTypeI :
                //                           (pSearchType == "B" ? Lang.txtChipTranTypeB :
                //                           (pSearchType == "M" ? Lang.txtMSOrder :
                //                           (pSearchType == "Y" ? Lang.txtCapitalTranTypeY :
                //                           (pSearchType == "S" ? Lang.txtHSCard :
                //                           (pSearchType == "H" ? Lang.typeCAPITALTRAN_H_DTL_Core :
                //                           (pSearchType == "O" ? Lang.txtCapitalTranO :
                //                           (pSearchType == "TB" ? Lang.txtCustChipTranTypeTB :
                //                           (pSearchType == "G" ? Lang.txtGMCard : Lang.txtFMSCard))))))));

                _sheet.Cells["B4"].Value = pSearchType == "I" ? langDict["GrpChip"] :
                                           (pSearchType == "B" ? langDict["GrpChipB"] :
                                           (pSearchType == "M" ? langDict["CapitalTranMDtl"] :
                                           (pSearchType == "Y" ? langDict["CapitalTranTypeY"] :
                                           (pSearchType == "S" ? langDict["CapitalTranTypeS"] :
                                           (pSearchType == "H" ? langDict["CapitalTranTypeH"] :
                                           (pSearchType == "O" ? langDict["CapitalTranTypeO"] :
                                           (pSearchType == "TB" ? langDict["CustChipTranTypeTB"] :
                                           (pSearchType == "G" ? langDict["CapitalTranTypeG"] : langDict["CapitalTranTypeF"]))))))));

                if (pSearchType == "B" || pSearchType == "TB") {
                    _sheet.Cells["A5"].Value = langDict["txtAgent"] + ": ";
                    //_sheet.Cells["B5"].Value += _TranDataLstMain.FirstOrDefault().wAgentName + "(" + _TranDataLstMain.FirstOrDefault().wAgentCode + ")";
                    _sheet.Cells["A6"].Value = "";
                    _sheet.Cells["B6"].Value = "";
                    //_sheet.Cells["C8"].Value = Lang.wComp;
                    //_sheet.Cells["D8"].Value = Lang.txtRptDeposit;
                    //_sheet.Cells["E8"].Value = Lang.txtRptWithdraw;
                    _sheet.Cells["C8"].Value = langDict["txtCompany"];
                    _sheet.Cells["D8"].Value = langDict["txtDeposit"];
                    _sheet.Cells["E8"].Value = langDict["txtWithdraw"];
                } else {
                    _sheet.Cells["B5"].Value = pCompaniesStr;
                    //_sheet.Cells["B6"].Value += _TranDataLstMain.FirstOrDefault().wAgentName + "(" + _TranDataLstMain.FirstOrDefault().wAgentCode + ")";
                }

                _sheet.Cells["I2"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _sheet.Cells["I3"].Value += _mainCompanyStr;//__compMainName;



                if (_TranDataLstMain.Count == 0) {
                    _sheet.Cells["A9"].Value = Lang.txtMsgNoRecord;
                }

                var _Currlst = from q in _TranDataLstMain
                               group q.wCurrCode
                               by new { q.wCurrCode };




                int _CurWorksheets = 0;

                //loop for add sheets
                foreach (var _Curr in _Currlst) {
                    _sheet = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _sheet = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode, _sheet);
                    } else {
                        _sheet.Name = string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode;
                    }

                    _sheet.Cells["D2"].Value = _Curr.Key.wCurrCode;// __wcf.GetCurrCode(pLocation);

                    _CurWorksheets++;
                }

                //reset sheet
                _CurWorksheets = 0;
                foreach (var _Curr in _Currlst) {
                    _sheet = __excel.Worksheets[_CurWorksheets];

                    List<GetRptChipTranDtlResult> _TranDataLst = _TranDataLstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();
                    int _startRow = 9;
                    //List<string> __AgentCodeList = _TranDataLst.OrderBy(x => x.wAgentCode).Select(x => x.wAgentCode).Distinct().ToList();
                    //foreach (var agentCode in _TranDataLst) {

                    //List<GetRptChipTranDtlResult> _TempTranDataLst = _TranDataLst.Where(x => x.wAgentCode == agentCode).OrderBy(x=>x.wTranDate).ToList();//這裡的時間排序有問題
                    if (pSearchType == "TB")
                        _sheet.Cells["B5"].Value = _TranDataLst.FirstOrDefault().wDepositor + "(" + _TranDataLst.FirstOrDefault().wTelbCustomerID + ")";
                    else if (pSearchType == "B")
                        _sheet.Cells["B5"].Value = _TranDataLst.FirstOrDefault().wAgentName + "(" + _TranDataLst.FirstOrDefault().wAgentCode + ")";
                    else {
                        _sheet.Cells["B6"].Value = _TranDataLst.FirstOrDefault().wAgentName + "(" + _TranDataLst.FirstOrDefault().wAgentCode + ")";
                    }

                    foreach (var item in _TranDataLst) {
                        _sheet.Cells["A" + _startRow.ToString()].Value = item.wTranDate.ToString(ConstantString.STR_DATE);
                        _sheet.Cells["B" + _startRow.ToString()].Value = item.wTranDate.ToString("HH:mm");
                        if (pSearchType == "B" || pSearchType == "TB") {
                            _sheet.Cells["C" + _startRow.ToString()].Value = (_lookupLangList.Where(q => q.wType == "TT_COMP" && q.wCode == item.wCompNo.ToString()).Select(s => s.wTitle).FirstOrDefault() ?? item.wCompName);
                            _sheet.Cells["D" + _startRow.ToString()].Value = item.wCSAmt == null ? "" : (item.wCSAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_Zero);
                            _sheet.Cells["E" + _startRow.ToString()].Value = item.wCRAmt == null ? "" : (item.wCRAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_Zero);
                            _sheet.Cells["E" + _startRow.ToString()].Style.Font.Color = System.Drawing.Color.Red;
                        } else {
                            _sheet.Cells["C" + _startRow.ToString()].Value = item.wRefNo;
                            _sheet.Cells["D" + _startRow.ToString()].Value = item.wCSAmt == null ? "" : (item.wCSAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_Zero);
                            _sheet.Cells["E" + _startRow.ToString()].Style.Font.Color = System.Drawing.Color.Red;
                            _sheet.Cells["E" + _startRow.ToString()].Value = item.wCRAmt == null ? "" : (item.wCRAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_Zero);
                        }
                        _sheet.Cells["F" + _startRow.ToString()].Value = item.wBalAmt == null ? "" : (item.wBalAmt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_Zero);
                        _sheet.Cells["G" + _startRow.ToString()].Value = item.wDepositor;
                        if (item.wIsSysTran == "Y")
                            _sheet.Cells["H" + _startRow].Value = langDict["txtYes"];
                        else
                            _sheet.Cells["H" + _startRow].Value = langDict["txtnot"];
                        _sheet.Cells["I" + _startRow.ToString()].Value = pShowUsrId ? item.wUpUsrId : item.wUpUserName;
                        _sheet.Cells["J" + _startRow.ToString()].Value = item.wRemark;
                        if (pIsInternalRemark == "Y")
                            _sheet.Cells["K" + _startRow.ToString()].Value = item.wSysRemark;
                        _startRow++;
                    }


                    //}
                    if (!(pSearchType == "B" || pSearchType == "TB")) {
                        double _sumValue = 0;
                        List<GetRptChipTranDtlResult> _sumLst = _TranDataLst.Where(w => w.wRptType == "D").ToList();
                        if (_TranDataLst.Where(w => w.wRptType == "B").Count() > 0) {
                            GetRptChipTranDtlResult _bRow = _TranDataLst.Where(w => w.wRptType == "B").First();
                            _sumValue += (_bRow != null) ? (double)_bRow.wBalAmt : 0;
                        }
                        foreach (GetRptChipTranDtlResult _r in _sumLst) {
                            _sumValue += ((_r.wCSAmt == null) ? (double)0 : (double)_r.wCSAmt);
                            _sumValue += ((_r.wCRAmt == null) ? (double)0 : (double)_r.wCRAmt);
                        }
                        //_sheet.Cells["A" + (_startRow + 2).ToString()].Value = Lang.txtChipSum + ":";
                        _sheet.Cells["A" + (_startRow + 2).ToString()].Value = langDict["txtChipTotal"];
                        //_sheet.Cells["B" + (_startRow + 2).ToString()].Value = _sumValue.ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                        _sheet.Cells["B" + (_startRow + 2).ToString()].Value = _sumValue.ToString(ConstantString.STR_AMT_FORMAT) + langDict["txtSuffix10K"];
                    }

                    if (_TranDataLst.Count == 0) {
                        _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                    }

                    _CurWorksheets++;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);//  Response.Write(ex.Message);
            }

            return __streamArr;
        }
    }
}
