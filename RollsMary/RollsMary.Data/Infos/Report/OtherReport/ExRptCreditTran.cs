using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 64. 借貸批額報表
    /// Export64RptCreditTran
    /// </summary>
    public class ExRptCreditTran : BaseExcelReport, IExcelReport {

        public ExRptCreditTran(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string _pIncludeAll = String.Empty;
            decimal _puCredit = 0;
            decimal _puCreditShare = 0;
            decimal _pShareCredit = 0;
            decimal _pMthInt = 0;
            decimal _pCashLoan = 0;
            decimal _pYellowCredit = 0;
            decimal _pForeignCredit = 0;
            decimal _pPokerCredit = 0;
            decimal _pForeignCapital = 0;
            string _pIncludeDownLine = String.Empty;
            string _pDirectCreditAcc = String.Empty;
            string _pSearchType = String.Empty;
            string _pIsLvl2Credit = String.Empty;
            decimal _rate = 10000;
            bool pShowUsrId = true;
            string pDisplayInactiveAccount = String.Empty;
            string pDeductFreezeM = String.Empty;
            string pNoBadDebts = String.Empty;

            try {
                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
                if (__valCollect["pIncludeAll"] is string) _pIncludeAll = __valCollect["pIncludeAll"].ToString();
                if (__valCollect["puCredit"] is string) if (!decimal.TryParse(__valCollect["puCredit"].ToString(), out _puCredit)) _puCredit = 0;
                if (__valCollect["puCreditShare"] is string) if (!decimal.TryParse(__valCollect["puCreditShare"].ToString(), out _puCreditShare)) _puCreditShare = 0;
                if (__valCollect["pShareCredit"] is string) if (!decimal.TryParse(__valCollect["pShareCredit"].ToString(), out _pShareCredit)) _pShareCredit = 0;
                if (__valCollect["pMthInt"] is string) if (!decimal.TryParse(__valCollect["pMthInt"].ToString(), out _pMthInt)) _pMthInt = 0;
                if (__valCollect["pCashLoan"] is string) if (!decimal.TryParse(__valCollect["pCashLoan"].ToString(), out _pCashLoan)) _pCashLoan = 0;
                if (__valCollect["pYellowCredit"] is string) if (!decimal.TryParse(__valCollect["pYellowCredit"].ToString(), out _pYellowCredit)) _pYellowCredit = 0;
                if (__valCollect["pForeignCredit"] is string) if (!decimal.TryParse(__valCollect["pForeignCredit"].ToString(), out _pForeignCredit)) _pForeignCredit = 0;
                if (__valCollect["pPokerCredit"] is string) if (!decimal.TryParse(__valCollect["pPokerCredit"].ToString(), out _pPokerCredit)) _pPokerCredit = 0;
                if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
                if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
                if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
                if (__valCollect["pIncludeDownLine"] is string) _pIncludeDownLine = __valCollect["pIncludeDownLine"].ToString();
                if (__valCollect["pDirectCreditAcc"] is string) _pDirectCreditAcc = __valCollect["pDirectCreditAcc"].ToString();
                if (__valCollect["pSearchType"] is string) _pSearchType = __valCollect["pSearchType"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                if (__valCollect["pForeignCapital"] is string) if (!decimal.TryParse(__valCollect["pForeignCapital"].ToString(), out _pForeignCapital)) _pForeignCapital = 0;
                if (__valCollect["pIsLvl2Credit"] is string) _pIsLvl2Credit = __valCollect["pIsLvl2Credit"].ToString();
                if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
                if (__valCollect["pDisplayInactiveAccount"] is string) pDisplayInactiveAccount = __valCollect["pDisplayInactiveAccount"].ToString();
                if (__valCollect["pDeductFreezeM"] is string) pDeductFreezeM = __valCollect["pDeductFreezeM"].ToString();
                if (__valCollect["pNoBadDebts"] is string) pNoBadDebts = __valCollect["pNoBadDebts"].ToString();


                if (pFDate == null)
                    pFDate = new DateTime(1911, 1, 1);
                if (pTDate == null)
                    pTDate = __localDateTimeNow;

                if (_pDirectCreditAcc == "N")
                    _pDirectCreditAcc = "";
                if (_pIncludeAll == "N")
                    _pIncludeAll = "";

                pType = "A";
                pCompNo = 0;
                var _info = new ReportInfo();
                __compGroupName = _info.GetSysValueByItemCode("COMPANY_GROUP");

                List<GetRptCreditTranResult> _creditTranReportLst = _info.GetCreditTranReport(pAgentCodeIn, _pIncludeAll, _puCredit, _puCreditShare, _pShareCredit, _pMthInt, pCompNo,
                    pType, pLineGrp, _pCashLoan, _pYellowCredit, _pForeignCredit, _pPokerCredit, _pIncludeDownLine, _pDirectCreditAcc, _pIsLvl2Credit, _pSearchType, pFDate, pTDate, _pForeignCapital,
                    pDisplayInactiveAccount, pDeductFreezeM, pNoBadDebts);
                if (!__isMacauTime && _creditTranReportLst.Count > 0) {
                    foreach (GetRptCreditTranResult _rec in _creditTranReportLst) {
                        if (_rec.wUpdDt != null) {
                            _rec.wUpdDt = ((DateTime)_rec.wUpdDt).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wUpdDt).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wUpdDt)) ? 1 : 0);
                        }
                    }
                }
                string _templatePath = __currDirectory + "ExcelTemplate\\RptCreditTran.xlsx"; //Server.MapPath("~/ExcelTemplate/RptCreditTran.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //_ws.Cells["A2"].Value += " 由 " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                // 借貸批額報表
                _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeCREDITTRANRPT_ReportGrp;
                _tempWS.Cells["A2"].Value += pAgentCode;
                _tempWS.Cells["E2"].Value += _puCredit.ToString() + " (" + Lang.tenk + ")";
                _tempWS.Cells["G2"].Value += _puCreditShare.ToString() + " (" + Lang.tenk + ")";
                _tempWS.Cells["I2"].Value += _pShareCredit.ToString() + " (" + Lang.tenk + ")";
                _tempWS.Cells["K2"].Value += _pForeignCredit.ToString() + " (" + Lang.tenk + ")";
                _tempWS.Cells["M2"].Value += _pMthInt.ToString() + " (" + Lang.tenk + ")";
                _tempWS.Cells["O2"].Value += _pCashLoan.ToString() + " (" + Lang.tenk + ")";
                _tempWS.Cells["Q2"].Value += _pYellowCredit.ToString() + " (" + Lang.tenk + ")";
                _tempWS.Cells["S2"].Value += _pForeignCredit.ToString() + " (" + Lang.tenk + ")";
                _tempWS.Cells["Y2"].Value += _pIncludeAll == "Y" ? Lang.txtIncludeTerminalHistory : Lang.txtValidRecordOnly;
                _tempWS.Cells["A3"].Value += " " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE) + " (" + __compMainName + ")";

                int _tempStartRow = 5;

                if (_creditTranReportLst.Count > 0) {
                    List<GetRptCreditTranResult> _grplst = _creditTranReportLst.GroupBy(p => new { p.wCurrCode }).OrderBy(p => p.Key.wCurrCode).Select(p => p.First()).ToList();
                    foreach (var _currCode in _grplst) {
                        ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_currCode.wCurrCode ?? "HKD", _tempWS);

                        int _startRow = _tempStartRow;
                        List<GetRptCreditTranResult> _grpCurrlst = new List<GetRptCreditTranResult>();
                        _grpCurrlst = _creditTranReportLst.Where(w => w.wCurrCode == _currCode.wCurrCode).ToList();

                        if (_grpCurrlst.Count() > 0) {
                            int _rowNum = _startRow;
                            string _rowNumStr = _rowNum.ToString();
                            foreach (var _i in _grpCurrlst) {
                                // _ws.Cells["A" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                                _ws.Cells["A" + _rowNumStr].Value = _i.wAgentCode_Display;
                                _ws.Cells["B" + _rowNumStr].Value = _i.wCName;
                                _ws.Cells["C" + _rowNumStr].Value = string.Empty;//_i.wTel;
                                _ws.Cells["D" + _rowNumStr].Value = string.Empty;//_i.wIDNo;
                                _ws.Cells["E" + _rowNumStr].Value = _i.CompanyName;
                                _ws.Cells["F" + _rowNumStr].Value = _i.wRealOutstanding_Sum / _rate;
                                _ws.Cells["G" + _rowNumStr].Value = _i.wCreditAmt / _rate;
                                _ws.Cells["H" + _rowNumStr].Value = _i.wCreditAmtDiff / _rate;
                                _ws.Cells["I" + _rowNumStr].Value = _i.wCreditCapitalAmt / _rate;
                                _ws.Cells["J" + _rowNumStr].Value = _i.wCreditCapitalAmtDiff / _rate;
                                _ws.Cells["K" + _rowNumStr].Value = _i.wCapitalAmt / _rate;
                                _ws.Cells["L" + _rowNumStr].Value = _i.wCapitalAmtDiff / _rate;
                                _ws.Cells["M" + _rowNumStr].Value = _i.wForeignCapitalAmt / _rate;
                                _ws.Cells["N" + _rowNumStr].Value = _i.wForeignCapitalAmtDiff / _rate;
                                _ws.Cells["O" + _rowNumStr].Value = _i.wMthInterestAmt / _rate;
                                _ws.Cells["P" + _rowNumStr].Value = _i.wMasterCasinoCreditAmt / _rate;
                                _ws.Cells["Q" + _rowNumStr].Value = _i.wMasterCasinoCreditAmtDiff / _rate;
                                _ws.Cells["R" + _rowNumStr].Value = (_i.wCreditAmt + _i.wCreditCapitalAmt + _i.wCapitalAmt + _i.wMthInterestAmt + _i.wMasterCasinoCreditAmt + _i.wForeignCapitalAmt) / _rate;
                                _ws.Cells["S" + _rowNumStr].Value = _i.wCashLoanAmt / _rate;
                                _ws.Cells["T" + _rowNumStr].Value = _i.wCashLoanAmtDiff / _rate;
                                _ws.Cells["U" + _rowNumStr].Value = _i.wCreditAmtYellow / _rate;
                                _ws.Cells["V" + _rowNumStr].Value = _i.wCreditAmtYellowDiff / _rate;
                                _ws.Cells["W" + _rowNumStr].Value = _i.wCreditAmtForeign / _rate;
                                _ws.Cells["X" + _rowNumStr].Value = _i.wCreditAmtForeignDiff / _rate;
                                _ws.Cells["Y" + _rowNumStr].Value = _i.wPokerCreditAmt / _rate;
                                _ws.Cells["Z" + _rowNumStr].Value = _i.wPokerCreditAmtDiff / _rate;
                                _ws.Cells["AA" + _rowNumStr].Value = _i.CreateDate;
                                _ws.Cells["AB" + _rowNumStr].Value = _i.wCreditDay;
                                _ws.Cells["AC" + _rowNumStr].Value = _i.wStatus;
                                _ws.Cells["AD" + _rowNumStr].Value = _i.wRemark;

                                if (_i.wURemark == "PAUSE") {
                                    _ws.Cells["AE" + _rowNumStr].Value = Lang.wURemarkOptPause;
                                } else if (_i.wURemark == "CIOU") {
                                    _ws.Cells["AE" + _rowNumStr].Value = Lang.wURemarkOptCIOU;
                                } else if (_i.wURemark == "PAUSE,CIOU") {
                                    _ws.Cells["AE" + _rowNumStr].Value = Lang.wURemarkOptPause + ", " + Lang.wURemarkOptCIOU;
                                } else {
                                    _ws.Cells["AE" + _rowNumStr].Value = _i.wURemark;
                                }

                                _ws.Cells["AF" + _rowNumStr].Value = pShowUsrId ? _i.wUsrId : _i.wUpdateUser;
                                _ws.Cells["AG" + _rowNumStr].Value = _i.wUpdDt != null ? _i.wUpdDt.Value.ToString(ConstantString.STR_DATEMINUTE) : "";

                                _rowNum++;
                                _rowNumStr = _rowNum.ToString();
                            }
                        } else {
                            _ws.Cells["A" + _startRow.ToString()].Value = Lang.global_msgNoRecord;
                        }
                    }
                }
                if (_creditTranReportLst.Count == 0) {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.global_msgNoRecord;
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}