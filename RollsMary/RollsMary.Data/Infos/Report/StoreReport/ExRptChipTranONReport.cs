using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;


namespace RollsMary.Data.Infos.Report.Store {
    class ExRptChipTranONReport : BaseExcelReport, IExcelReport {


        public ExRptChipTranONReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pDepositor = "";
            string pLocationName = "";


            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pDepositor"] is string) pDepositor = __valCollect["pDepositor"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\RptChipTranON.xlsx";
            var _info = new ReportInfo();
            try {
                string _langType = "typeRCHIPTRANON_Report";

                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
                langDict = new Dictionary<string, string>();
                ////AddLangDict
                AddLangDict("txtTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTime", Lang.wTime, _langType));                                          // 時間
                AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.wComp));                                               // 公司
                AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.mAgent));                                              // 戶口
                AddLangDict("txtAccountCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccountCName", Lang.txtAgentCName));                             // 戶口名稱
                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.global_txtCurrency));                                // 貨幣
                AddLangDict("txtAmount10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmount10k", Lang.global_txtAmount10k));                             // 金額(萬)
                AddLangDict("txtAction", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAction", Lang.wActionTypeTitle));                                      // 動作
                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.wUpdBy));                                                  // 經手人
                AddLangDict("txtAuthBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAuthBy", Lang.wAuthoize));                                             // 授權人
                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.wRemark));                                               // 備註
                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));                                    // 沒有記錄
                AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All));                                                         // 所有
                AddLangDict("global_txt10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txt10k", Lang.global_txt10k));                                 // 萬



                if (pCompNo == 0)
                    pCompaniesStr = langDict["txtAll"];
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }

                List<GetRptChipTranONResult> _lstMain = _info.GetRptChipTranON(pAgentCodeIn, pDepositor, pCompNo, pCageCodeIn, pFDate, pTDate, pType);


                //=================================

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                ExcelWorksheet _wsnew;

                //新增新舊存款報表
                //_ws.Cells["B2"].Value = pLocationName;
                //_ws.Cells["B3"].Value = pLocationName;
                //_ws.Cells["B4"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + (pTDate == null ? string.Empty : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                ////_tempWS.Cells["F2"].Value = __wcf.GetCurrCode(pLocation);
                //_ws.Cells["I2"].Value = pDepositor;
                //_ws.Cells["M2"].Value = pCompaniesStr;
                ////_ws.Cells["M2"].Value = __compMainName;
                //_ws.Cells["M3"].Value = langDict["global_txt10k"];
                //_ws.Cells["M4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);


                //_ws.Cells["A3"].Value = langDict["txtTime"];
                //_ws.Cells["B3"].Value = langDict["txtCompany"];
                //_ws.Cells["C3"].Value = langDict["txtAccount"];
                //_ws.Cells["D3"].Value = langDict["txtAccountCName"];
                //_ws.Cells["E3"].Value = langDict["txtCurrCode"];
                //_ws.Cells["F3"].Value = langDict["txtAmount10k"];
                //_ws.Cells["G3"].Value = langDict["txtAction"];
                //_ws.Cells["H3"].Value = langDict["txtUpdBy"];
                //_ws.Cells["I3"].Value = langDict["txtAuthBy"];
                //_ws.Cells["J3"].Value = langDict["txtRemark"];

                //if (_lstMain.Count == 0) {
                //    _ws.Cells["A6"].Value = langDict["txtNoRecord"];
                //}

                //int _CurWorksheets = 0;
                int _startRow = 6;

                //_ws = __excel.Worksheets[_CurWorksheets];


                if (_lstMain.Count() > 0) {

                    //2021-05-28 kim
                    int i = 0;
                    foreach (var Curr in _lstMain.Select(x => x.wCurrCode).Distinct()) {

                        if (i == 0) {
                            _wsnew = _ws;
                            _wsnew.Name = Curr;
                            i++;
                        }
                        else {
                            __excel.Worksheets.AddCopy(Curr, _ws);
                            _wsnew = __excel.Worksheets[Curr];
                        }

                        _wsnew.Cells["B2"].Value = pLocationName;
                        _wsnew.Cells["B3"].Value = pLocationName;
                        _wsnew.Cells["B4"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + (pTDate == null ? string.Empty : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                        
                        _wsnew.Cells["I2"].Value = pDepositor;
                        _wsnew.Cells["M2"].Value = pCompaniesStr;

                        _wsnew.Cells["M3"].Value = langDict["global_txt10k"];
                        _wsnew.Cells["M4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();

                        foreach (var item in _lstMain) {

                            int j = 0;
                            if (item.wCurrCode == Curr) {

                                if (j == 0) {
                                    //2021-06-08 kim
                                    string _lang = "zh-TW";
                                    string _Type = "rChipTranON";
                                    List<GetRptLangResult> _langLstChip = _info.GetRptLang(pLangCode, _Type);
                                    _wsnew.Cells["E2"].Value = _info.GetRptTranslatedCode(_langLstChip, _lang, item.wCurrCode, item.wCurrCode, "rChipTranON");
                                    
                                    j++;
                                }
                                _wsnew.Cells["A" + _rowNumStr].Value = Convert.ToDateTime(item.wCurDateTime).ToString(ConstantString.STR_DATEMINUTE);
                                _wsnew.Cells["B" + _rowNumStr].Value = item.wCompCName;
                                _wsnew.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                                _wsnew.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                                _wsnew.Cells["E" + _rowNumStr].Value = item.wLabel;
                                _wsnew.Cells["F" + _rowNumStr].Value = item.wDepositor;
                                _wsnew.Cells["G" + _rowNumStr].Value = item.wTranType == "CS" ? Lang.typeChipTran_CS : Lang.typeChipTran_CR;
                                _wsnew.Cells["H" + _rowNumStr].Value = item.wStoreType == "OLD" ? Lang.typeOldStoreType : (item.wStoreType == "NEW" ? Lang.typeNewStoreType : "");
                                _wsnew.Cells["I" + _rowNumStr].Value = item.wAmt / 10000;
                                _wsnew.Cells["J" + _rowNumStr].Value = item.wTotSetAmt_Cash / 10000;
                                _wsnew.Cells["K" + _rowNumStr].Value = item.wGrpTotAmt_Cash / 10000;
                                _wsnew.Cells["L" + _rowNumStr].Value = item.wIsSysTran == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                                _wsnew.Cells["M" + _rowNumStr].Value = item.wRemark;
                                _wsnew.Cells["N" + _rowNumStr].Value = item.wSysRemark;
                                _wsnew.Cells["N" + _rowNumStr].Style.WrapText = false;
                                _wsnew.Cells["O" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                                _wsnew.Cells["P" + _rowNumStr].Value = item.wUpdByCName;
                                _wsnew.Cells["Q" + _rowNumStr].Value = item.wDeptCName;
                                _rowNum++;
                                _rowNumStr = _rowNum.ToString();
                            }
                        }

                        
                    }
                   
                    //int _rowNum = _startRow;
                    //string _rowNumStr = _rowNum.ToString();
                    //char[] _ALChars = "I".ToCharArray();

                    //foreach (var item in _lstMain) {
                    //    _ws.Cells["A" + _rowNumStr].Value = Convert.ToDateTime(item.wCurDateTime).ToString(ConstantString.STR_DATEMINUTE);
                    //    _ws.Cells["B" + _rowNumStr].Value = item.wCompCName;
                    //    _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                    //    _ws.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                    //    _ws.Cells["E" + _rowNumStr].Value = item.wLabel;
                    //    _ws.Cells["F" + _rowNumStr].Value = item.wDepositor;
                    //    _ws.Cells["G" + _rowNumStr].Value = item.wTranType == "CS" ? Lang.typeChipTran_CS : Lang.typeChipTran_CR;
                    //    _ws.Cells["H" + _rowNumStr].Value = item.wStoreType == "OLD" ? Lang.typeOldStoreType : (item.wStoreType == "NEW" ? Lang.typeNewStoreType : "");
                    //    _ws.Cells["I" + _rowNumStr].Value = item.wAmt / 10000;
                    //    _ws.Cells["J" + _rowNumStr].Value = item.wTotSetAmt_Cash / 10000;
                    //    _ws.Cells["K" + _rowNumStr].Value = item.wGrpTotAmt_Cash / 10000;
                    //    _ws.Cells["L" + _rowNumStr].Value = item.wIsSysTran == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                    //    _ws.Cells["M" + _rowNumStr].Value = item.wRemark;
                    //    _ws.Cells["N" + _rowNumStr].Value = item.wSysRemark;
                    //    _ws.Cells["O" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                    //    _ws.Cells["P" + _rowNumStr].Value = item.wUpdByCName;
                    //    _ws.Cells["Q" + _rowNumStr].Value = item.wDeptCName;


                    //    _rowNum++;
                    //    _rowNumStr = _rowNum.ToString();
                    //}


                } 
                else {
                    _ws.Cells["A6"].Value = langDict["txtNoRecord"];
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
