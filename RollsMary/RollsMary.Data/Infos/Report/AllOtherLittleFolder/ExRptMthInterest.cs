using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 6.MthInterest
    /// Export6RptMonthlyInterest
    /// </summary>
    public class ExRptMthInterest : BaseExcelReport, IExcelReport {

        public ExRptMthInterest(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            int pCompNo = 0;
            string pAgentCodeIn = "";
            string pLocation = "";
            string pLocationName = "";
            string pDateOptType = "";
            DateTime? _pFIntDate = (DateTime?)null;
            DateTime? _pTIntDate = (DateTime?)null;
            DateTime? _pFUpdtDate = (DateTime?)null;
            DateTime? _pTUpdtDate = (DateTime?)null;

            DateTime pFIntDate = DateTime.MinValue;
            DateTime pTIntDate = DateTime.MaxValue;
            DateTime pFUpdtDate = DateTime.MinValue;
            DateTime pTUpdtDate = DateTime.MaxValue;
            string pLineGrp = "";
            bool pShowUsrId = true;

            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pDateOptType"] is string) pDateOptType = __valCollect["pDateOptType"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            if (pDateOptType.Equals(DateOptType.ID.ToString())) {
                pFIntDate = pFDate.GetValueOrDefault(DateTime.MinValue);
                pTIntDate = pTDate.GetValueOrDefault(DateTime.MaxValue);
                _pFIntDate = pFDate;
                _pTIntDate = pTDate;
            } else {
                pFUpdtDate = pFDate.GetValueOrDefault(DateTime.MinValue);
                pTUpdtDate = pTDate.GetValueOrDefault(DateTime.MaxValue);
                _pFUpdtDate = pFDate;
                _pTUpdtDate = pTDate;
            }

            try {
                var _info = new ReportInfo();
                List<GetRptMonthlyInterestResult> _recDefaultLstMain = _info.GetRptMonthlyInterest(pCompNo, pCageCodeIn, pAgentCodeIn, pLineGrp, _pFIntDate, _pTIntDate, _pFUpdtDate, _pTUpdtDate,
                    pLocation, pLocationGrp);

                string _langType = "rRptMthInterest";
                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
                langDict = new Dictionary<string, string>();
                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord, _langType));
                AddLangDict("txtTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.global_txtTo, _langType));
                AddLangDict("txtInterestPeriod", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtInterestPeriod", Lang.txtInterDate, _langType));
                AddLangDict("txtSum", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSum", Lang.txtSum));



                if (!__isMacauTime && _recDefaultLstMain.Count() > 0) {
                    foreach (var _rec in _recDefaultLstMain) {
                        _rec.wDepositDateTime = _rec.wDepositDateTime.AddHours(-8).AddHours(__timeZoneDiff);
                        _rec.wDepositDateTime.AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime(_rec.wDepositDateTime)) ? 1 : 0);
                        _rec.wUpdDt = _rec.wUpdDt.AddHours(-8).AddHours(__timeZoneDiff);
                        _rec.wUpdDt.AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime(_rec.wUpdDt)) ? 1 : 0);
                    }
                }

                string _templatePath = __currDirectory + "ExcelTemplate\\RptMonthlyInterest.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                char[] _ALChars = "ABCDEFGHIJKLMNOPQRSTUVWXY".ToCharArray();
                //Headers

                _ws.Cells["A1"].Value = __compGroupName + _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRRPTMTHINTERESTRPT_Report, _langType);
                _ws.Cells["E2"].Value = _info.GetCurrencyCode(pLocation);
                _ws.Cells["B2"].Value = pLocationName;


                if (pFIntDate != DateTime.MinValue && pTIntDate != DateTime.MaxValue) {
                    _ws.Cells["A3"].Value = langDict["txtInterestPeriod"] + ": ";
                    _ws.Cells["B3"].Value = pFIntDate.ToString(ConstantString.STR_DATE) + " " + langDict["txtTo"] + " " + pTIntDate.ToString(ConstantString.STR_DATE);
                } else {
                    _ws.Cells["A3"].Value = Lang.txtOperateDate + ": ";
                    _ws.Cells["B3"].Value = pFUpdtDate.ToString(ConstantString.STR_DATE) + " " + langDict["txtTo"] + " " + pTUpdtDate.ToString(ConstantString.STR_DATE);
                }

                _ws.Cells["W3"].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate) + ":" + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["W4"].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtPrintLocation) + ": " + __compMainName;

                string _headerRowStr = "5";
                _ws.Cells["A" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", _ws.Cells["A" + _headerRowStr].Value.ToString());
                _ws.Cells["B" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentName", _ws.Cells["B" + _headerRowStr].Value.ToString());
                _ws.Cells["C" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompanyName", _ws.Cells["C" + _headerRowStr].Value.ToString());
                _ws.Cells["D" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMthEndInterest", _ws.Cells["D" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["E" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollingAmt", _ws.Cells["E" + _headerRowStr].Value.ToString());
                _ws.Cells["F" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDepositor", _ws.Cells["F" + _headerRowStr].Value.ToString());
                _ws.Cells["G" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", _ws.Cells["G" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["H" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtwMIType", _ws.Cells["H" + _headerRowStr].Value.ToString(), _langType); //OP#33830 新月息報表修改  加一行新月息，顯示單號是否為新月息 
                _ws.Cells["I" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStoreChip", _ws.Cells["I" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["J" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStoreDate", _ws.Cells["J" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["K" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMthInterest", _ws.Cells["K" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["L" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPayMth", _ws.Cells["L" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["M" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPayDate", _ws.Cells["M" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["N" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtInterestPaid", _ws.Cells["N" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["O" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPenalty", _ws.Cells["Q" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["R" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPoint", _ws.Cells["R" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["S" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFinalInterest", _ws.Cells["S" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["V" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFinalPenality", _ws.Cells["V" + _headerRowStr].Value.ToString(), _langType);
                _ws.Cells["W" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", _ws.Cells["W" + _headerRowStr].Value.ToString());
                _ws.Cells["X" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdDt", _ws.Cells["X" + _headerRowStr].Value.ToString());
                _ws.Cells["Y" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", _ws.Cells["Y" + _headerRowStr].Value.ToString());

                if (_recDefaultLstMain.Count == 0) {
                    _ws.Cells["A6"].Value = langDict["txtNoRecord"];
                } else {

                    var _Currlst = from q in _recDefaultLstMain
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

                        int _sBase = 10000;
                        int _startRow = 7;

                        _ws = __excel.Worksheets[_CurWorksheets];

                        List<GetRptMonthlyInterestResult> _recDefaultLst = _recDefaultLstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                        if (_recDefaultLst.Count > 0) {

                            List<GetRptMonthlyInterestResult> _lstT = _recDefaultLst.Where(p => p.wStatus.ToString().Equals("T")).ToList();
                            List<GetRptMonthlyInterestResult> _lstS = _recDefaultLst.Where(p => p.wStatus.ToString().Equals("S")).ToList();

                            if (_lstS.Count == 0)
                                _ws.Cells["A6"].Value = langDict["txtNoRecord"];

                            if (_lstS.Count > 0) {
                                _ws.Cells["A" + _startRow.ToString()].Value = Lang.wStatus + ": " + Lang.wStatus_S_InterestDist;
                                _ws.Cells["A" + _startRow.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;
                                _startRow++;
                                for (int i = 0; i < _lstS.Count; i++) {
                                    string rownum = (_startRow + i).ToString();
                                    _ws.Cells["A" + rownum].Value = _lstS[i].wAgentCode_Display;
                                    _ws.Cells["B" + rownum].Value = _lstS[i].wAgentCName;
                                    //_ws.Cells["C" + rownum].Value = _lstS[i].wCompCName;
                                    _ws.Cells["C" + rownum].Value = _lstS[i].wCageCName;
                                    _ws.Cells["D" + rownum].Value = _lstS[i].wTtlCapitalAmount / _sBase;
                                    _ws.Cells["E" + rownum].Value = _lstS[i].wTtlRolling / _sBase;
                                    _ws.Cells["F" + rownum].Value = _lstS[i].wCustCName;
                                    _ws.Cells["G" + rownum].Value = _lstS[i].wRefNo;
                                    _ws.Cells["H" + rownum].Value = _lstS[i].wMIType != "PHP_XIGANG" ? "" : IswMITypeOptionLst.Options.Where(w => w.Key == _lstS[i].wMIType).FirstOrDefault()?.Title;  //OP#33830 新月息報表修改  加一行新月息，顯示單號是否為新月息 
                                    _ws.Cells["I" + rownum].Value = _lstS[i].wCapitalAmount / _sBase;
                                    _ws.Cells["J" + rownum].Value = _lstS[i].wDepositDateTime.ToString(ConstantString.STR_DATE);
                                    _ws.Cells["K" + rownum].Value = _lstS[i].wRate;
                                    _ws.Cells["L" + rownum].Value = _lstS[i].wYearMth;
                                    _ws.Cells["M" + rownum].Value = _lstS[i].wInterestDate.ToString(ConstantString.STR_DATE);
                                    _ws.Cells["N" + rownum].Value = _lstS[i].wInterestAmount / _sBase;
                                    _ws.Cells["O" + rownum].Value = _lstS[i].wChargePenalty / _sBase;
                                    _ws.Cells["P" + rownum].Value = _lstS[i].wChargeBFExpAmount / _sBase;
                                    _ws.Cells["Q" + rownum].Value = _lstS[i].wChargeBFExpCardAmount / _sBase;
                                    _ws.Cells["R" + rownum].Value = _lstS[i].wPoint;
                                    _ws.Cells["S" + rownum].Value = _lstS[i].wConfrimInterestAmount / _sBase;
                                    _ws.Cells["T" + rownum].Value = _lstS[i].wConfrimPenalty / _sBase;
                                    _ws.Cells["U" + rownum].Value = _lstS[i].wConfrimBFExpAmount / _sBase;
                                    _ws.Cells["V" + rownum].Value = _lstS[i].wConfrimBFExpCardAmount / _sBase;
                                    _ws.Cells["W" + rownum].Value = _lstS[i].wRemark;
                                    _ws.Cells["X" + rownum].Value = _lstS[i].wUpdDt.ToString(ConstantString.STR_DATEMINUTE);
                                    _ws.Cells["Y" + rownum].Value = pShowUsrId ? _lstS[i].wUsrId : _lstS[i].wUpdCName;
                                    //set border                     
                                    foreach (var row in _ALChars) {
                                        _ws.Cells[row + rownum].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                    }

                                }
                                //Total
                                foreach (var row in _ALChars) {
                                    // _ws.Cells[row + (_startRow + _lstS.Count).ToString()].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                    _ws.Cells[row + (_startRow + _lstS.Count).ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                }
                                _ws.Cells["Q" + (_startRow + _lstS.Count).ToString()].Value = langDict["txtSum"] + ":";

                                _ws.Cells["R" + (_startRow + _lstS.Count).ToString()].Value = _lstS.Sum(p => p.wPoint);

                                _ws.Cells["S" + (_startRow + _lstS.Count).ToString()].Value = _lstS.Sum(p => p.wConfrimInterestAmount) / _sBase;

                                _ws.Cells["T" + (_startRow + _lstS.Count).ToString()].Value = _lstS.Sum(p => p.wConfrimPenalty) / _sBase;

                                //for T start row
                                _startRow = _startRow + _lstS.Count + 2;
                            }

                            if (_lstT.Count > 0) {
                                _ws.Cells["A" + _startRow.ToString()].Value = Lang.wStatus + ": " + Lang.wStatus_T_InterestCancel;
                                _ws.Cells["A" + _startRow.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;
                                _startRow++;
                                for (int i = 0; i < _lstT.Count; i++) {
                                    string rownum = (_startRow + i).ToString();
                                    _ws.Cells["A" + rownum].Value = _lstT[i].wAgentCode_Display;
                                    _ws.Cells["B" + rownum].Value = _lstT[i].wAgentCName;
                                    //_ws.Cells["C" + rownum].Value = _lstT[i].wCompCName;
                                    _ws.Cells["C" + rownum].Value = _lstT[i].wCageCName;
                                    _ws.Cells["D" + rownum].Value = _lstT[i].wTtlCapitalAmount / _sBase;
                                    _ws.Cells["E" + rownum].Value = _lstT[i].wTtlRolling / _sBase;
                                    _ws.Cells["F" + rownum].Value = _lstT[i].wCustCName;
                                    _ws.Cells["G" + rownum].Value = _lstT[i].wRefNo;
                                    _ws.Cells["H" + rownum].Value = _lstT[i].wMIType != "PHP_XIGANG" ? "" : IswMITypeOptionLst.Options.Where(w => w.Key == _lstS[i].wMIType).FirstOrDefault()?.Title; //OP#33830 新月息報表修改  加一行新月息，顯示單號是否為新月息 
                                    _ws.Cells["I" + rownum].Value = _lstT[i].wCapitalAmount / _sBase;
                                    _ws.Cells["J" + rownum].Value = _lstT[i].wDepositDateTime.ToString(ConstantString.STR_DATE);
                                    _ws.Cells["K" + rownum].Value = _lstT[i].wRate;
                                    _ws.Cells["L" + rownum].Value = _lstT[i].wYearMth;
                                    _ws.Cells["M" + rownum].Value = _lstT[i].wInterestDate.ToString(ConstantString.STR_DATE);
                                    _ws.Cells["N" + rownum].Value = _lstT[i].wInterestAmount / _sBase;
                                    _ws.Cells["O" + rownum].Value = _lstT[i].wChargePenalty / _sBase;
                                    _ws.Cells["P" + rownum].Value = _lstT[i].wChargeBFExpAmount / _sBase;
                                    _ws.Cells["Q" + rownum].Value = _lstT[i].wChargeBFExpCardAmount / _sBase;
                                    _ws.Cells["R" + rownum].Value = _lstT[i].wPoint;
                                    _ws.Cells["S" + rownum].Value = _lstT[i].wConfrimInterestAmount / _sBase;
                                    _ws.Cells["T" + rownum].Value = _lstT[i].wConfrimPenalty / _sBase;
                                    _ws.Cells["U" + rownum].Value = _lstT[i].wConfrimBFExpAmount / _sBase;
                                    _ws.Cells["V" + rownum].Value = _lstT[i].wConfrimBFExpCardAmount / _sBase;
                                    _ws.Cells["W" + rownum].Value = _lstT[i].wRemark;
                                    _ws.Cells["X" + rownum].Value = _lstT[i].wUpdDt.ToString(ConstantString.STR_DATEMINUTE);
                                    _ws.Cells["Y" + rownum].Value = pShowUsrId ? _lstT[i].wUsrId : _lstT[i].wUpdCName;
                                    //set border                     
                                    foreach (var row in _ALChars) {
                                        _ws.Cells[row + rownum].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                    }

                                }
                                //Total   
                                foreach (var row in _ALChars) {
                                    //_ws.Cells[row + (_startRow + _lstT.Count).ToString()].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                    _ws.Cells[row + (_startRow + _lstT.Count).ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                }
                                _ws.Cells["Q" + (_startRow + _lstT.Count).ToString()].Value = langDict["txtSum"] + ":";

                                _ws.Cells["R" + (_startRow + _lstT.Count).ToString()].Value = _lstT.Sum(p => p.wPoint);

                                _ws.Cells["S" + (_startRow + _lstT.Count).ToString()].Value = _lstT.Sum(p => p.wConfrimInterestAmount) / _sBase;

                                _ws.Cells["T" + (_startRow + _lstT.Count).ToString()].Value = _lstT.Sum(p => p.wConfrimPenalty) / _sBase;
                            }

                            //auto fit
                            int columnCount = _ws.CalculateMaxUsedColumns();
                            for (int i = 0; i < columnCount; i++)
                                _ws.Columns[i].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);

                            if (pLineGrp != "") {
                                _ws.Columns["D"].Delete();
                                _ws.Columns["E"].Delete();
                                _ws.Columns["L"].Delete();
                                _ws.Columns["R"].Delete();
                            }
                        }
                        _CurWorksheets++;
                    }
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}
