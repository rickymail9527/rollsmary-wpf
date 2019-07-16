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
    class ExRptStoreTypeTranLstReport : BaseExcelReport, IExcelReport {


        public ExRptStoreTypeTranLstReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            bool pShowUsrId = true;

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptStoreTypeTranLstTemp.xlsx";
            var _info = new ReportInfo();
            try {
                string _langType = "rChipTranBReport";

                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
                langDict = new Dictionary<string, string>();
                //AddLangDict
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
                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));                                       // 沒有記錄
                AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All));                                                         // 所有
                AddLangDict("C_TO_W", _info.GetRptTranslatedCode(_langLst, pLangCode, "C_TO_W", Lang.txtC_TO_W));                                             // 存C轉WINC
                AddLangDict("W_TO_C", _info.GetRptTranslatedCode(_langLst, pLangCode, "W_TO_C", Lang.txtW_TO_C));                                             // WINC轉存C

                if (pCompNo == 0)
                    pCompaniesStr = langDict["txtAll"];
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }

                List<GetRptStoreTypeTranLstResult> _lstMain = _info.GetRptStoreTypeTranLst(pFDate ?? DateTime.Now, pTDate ?? DateTime.Now, pCompNo, pAgentCodeIn, pCurrCode, pType, pLineGrp, pIncludeInactiveAccount);


                //=================================

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];


                _ws.Cells["A3"].Value = langDict["txtTime"];
                _ws.Cells["B3"].Value = langDict["txtCompany"];
                _ws.Cells["C3"].Value = langDict["txtAccount"];
                _ws.Cells["D3"].Value = langDict["txtAccountCName"];
                _ws.Cells["E3"].Value = langDict["txtCurrCode"];
                _ws.Cells["F3"].Value = langDict["txtAmount10k"];
                _ws.Cells["G3"].Value = langDict["txtAction"];
                _ws.Cells["H3"].Value = langDict["txtUpdBy"];
                _ws.Cells["I3"].Value = langDict["txtAuthBy"];
                _ws.Cells["J3"].Value = langDict["txtRemark"];

                if (_lstMain.Count == 0) {
                    _ws.Cells["A4"].Value = langDict["txtNoRecord"];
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
                    int _startRow = 4;

                    _ws = __excel.Worksheets[_CurWorksheets];

                    List<GetRptStoreTypeTranLstResult> _lst = _lstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                    if (_lst.Count() > 0) {
                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();
                        char[] _ALChars = "I".ToCharArray();

                        foreach (var item in _lst) {
                            _ws.Cells["A" + _rowNumStr].Value = Convert.ToDateTime(item.wUpdDt).ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["B" + _rowNumStr].Value = item.wCompCName;
                            _ws.Cells["C" + _rowNumStr].Value = item.Agent;
                            _ws.Cells["D" + _rowNumStr].Value = item.AgentName;
                            _ws.Cells["E" + _rowNumStr].Value = item.wCurrCName;
                            _ws.Cells["F" + _rowNumStr].Value = (item.wCashChip / (decimal)10000); //* ((item.wTranType == "CS") ? 1 : -1));
                            _ws.Cells["G" + _rowNumStr].Value = langDict[item.wType];
                            _ws.Cells["H" + _rowNumStr].Value = pShowUsrId ? item.wUpdUsrId : item.wUpdBy;
                            _ws.Cells["I" + _rowNumStr].Value = pShowUsrId ? item.wAuthUsrId : item.wAuthBy;
                            _ws.Cells["J" + _rowNumStr].Value = item.wRemark;


                            //foreach (char _c in _ALChars) {
                            //    _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            //    _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            //}

                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                        //int _endRow = _rowNum;
                        //if (_endRow > 0) {
                        //    CellRange crr = _ws.Rows[_endRow - 1].Cells;
                        //    crr["H"].Value = langDict["txtSum"] + ":";
                        //    foreach (char _c in _ALChars) {
                        //        crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                        //        crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        //        crr[_c.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //    }
                        //    char[] _ALCharsAll = "HI".ToCharArray();
                        //    foreach (char _c in _ALCharsAll) {
                        //        crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        //    }
                        //}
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
