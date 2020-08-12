using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SMSForeignCustStatusModel {
        public string wOperateCompany { get; set; }

        public string wForeignStatus { get; set; }

        public string wStatusForeign { get; set; }

        public System.Nullable<int> wSeqNo { get; set; }

        public string wAgentCode_Display { get; set; }

        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wAgentCodeIn { get; set; }

        public long wCustomerRID { get; set; }

        public string wGameSite { get; set; }

        public string wGameSiteName { get; set; }

        public string wGameSiteEName { get; set; }

        public string wTableName { get; set; }

        public string wRefNo { get; set; }

        private string __wCustCName;
        public string wCustCName {
            get {
                return Utils.GetSMSMaskClientName(__wCustCName, true);
            }
            set {
                __wCustCName = value;
            }
        }


        public string wCapitalCurrCodeDisplay { get; private set; }

        public string _wCapitalCurrCode { get; set; }
        public string wCapitalCurrCode { get { return _wCapitalCurrCode; } set { _wCapitalCurrCode = value; wCapitalCurrCodeDisplay = _wCapitalCurrCode?.ToSMSLvl3Tag(); } }


        public string wCapitalCurrCodeCName { get; set; }

        public decimal wCapitalFxRate { get; set; }

        public decimal wCapitalFxRateDiv { get; set; }

        public string wCustCurrCodeDisplay { get; private set; }

        public string _wCustCurrCode { get; set; }
        public string wCustCurrCode { get { return _wCustCurrCode; } set { _wCustCurrCode = value; wCustCurrCodeDisplay = _wCustCurrCode?.ToSMSLvl3Tag(); } }

        public string wCustCurrCodeCName { get; set; }

        public decimal wCustFxRate { get; set; }

        public decimal wCustFxRateDiv { get; set; }

        public decimal wCapitalToCompFxRate { get; set; }

        public decimal wCapitalToCompFxRateDiv { get; set; }

        public decimal wCustToCompFxRate { get; set; }

        public decimal wCustToCompFxRateDiv { get; set; }

        public string wCapitalType { get; set; }

        public decimal wCapital { get; set; }

        public decimal wRolling { get; set; }

        public decimal wWinLoss { get; set; }

        public System.Nullable<decimal> wRollingHKD { get; set; }

        public System.Nullable<decimal> wCapitalHKD { get; set; }

        public System.Nullable<decimal> wWinLossHKD { get; set; }

        public string wHaveExchangeDiff { get; set; }

        public System.Nullable<decimal> wRollingHKD_Comp { get; set; }

        public System.Nullable<decimal> wCapitalHKD_Comp { get; set; }

        public System.Nullable<decimal> wWinLossHKD_Comp { get; set; }

        public decimal wAmount { get; set; }

        public string wAgentPortion { get; set; }

        public decimal wCommRate { get; set; }

        public string wPlayType { get; set; }

        public decimal wOpenBalance { get; set; }

        public string wOpenBalanceRemark { get; set; }

        public decimal wCapitalTempSMS { get; set; }

        public string wGunterLogin { get; set; }

        public string wGunterPassword { get; set; }

        public string wExternalAgentCodeName { get; set; }

        public string wFollowStaff { get; set; }

        public string wFollowStaffTel { get; set; }

        public decimal wCapitalThisGame { get; set; }

        public string wCapitalTempRemark { get; set; }

        public decimal wTotRollingHKD { get; set; }

        public decimal wTotWinLossHKD { get; set; }

        public decimal wTotRollingHKD_Comp { get; set; }

        public decimal wTotWinLossHKD_Comp { get; set; }

        public string wType { get; set; }

        public string wUpdByCName { get; set; }

        public string wUsrId { get; set; }

        public System.Nullable<decimal> wBFRollingTotal { get; set; }

        public System.Nullable<decimal> wBFWinLossTotal { get; set; }

        public decimal wBFWinLossTotalHKD { get; set; }

        public decimal wBFWinLossTotalHKD_Comp { get; set; }

        public decimal wRealWinLoss_CustSettle { get; set; }

        public string wRemark { get; set; }

        public System.Nullable<System.DateTime> wInDateTime { get; set; }

        public System.Nullable<System.DateTime> wOutDateTime { get; set; }

        public DateTime wDate { get; set; }

        public System.Nullable<decimal> wCashOut { get; set; }

        public System.Nullable<decimal> wCashOutHKD { get; set; }

        public System.Nullable<decimal> wTotCashOut { get; set; }

        public System.Nullable<decimal> wTotCashOutHKD { get; set; }

        public decimal wTtlPoint { get; set; }

        public decimal wTtlExpense { get; set; }

        public string wWrittenLang { get; set; }

        public string wAgentLine { get; set; }

        public string wAccountType { get; set; }

        public decimal wGambleTableDownAmt { get; set; }

        public decimal wGambleTableUpAmt { get; set; }

        public string wCapitalTmpStr { get; set; }

        private string __wAddCapitalLstStr;

        public string wAddCapitalLstStr {
            get {
                string _rtn = "";

                string[] _addCapitalLst = wCapitalTmpStr.Split('+');
                decimal _addCapital = decimal.Zero;
                decimal _totalAddCapital = decimal.Zero;

                foreach (string addCapitalStr in _addCapitalLst) {
                    bool _canTry = decimal.TryParse(addCapitalStr, out _addCapital);
                    if (_rtn != "")
                        _rtn += " + ";
                    _rtn += Func.FormatAmtWithBillionString(_addCapital, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                    _totalAddCapital += _addCapital;
                }
                _rtn += " " + wCapitalCurrCodeDisplay +
                        ((wCapitalCurrCode != wCustCurrCode) ? "(" +
                        Func.FormatAmtWithBillionString(_totalAddCapital * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCustCurrCodeDisplay + ")"
                        : "");

                return _rtn;
            }
            set { __wAddCapitalLstStr = value; }
        }

        public string wAccountTypeStr {
            get {
                return "<wtxtAccountType" + wAccountType + ">";
            }
            set { wAccountTypeStr = value; }
        }

        private string __wCapitalStr = "";

        public string wCapitalStr {
            get {
                string _rtn = __wCapitalStr;
                //decimal _capital = (decimal)wCapital;
                decimal _capital = (decimal)wCapitalThisGame;
                //decimal _capitalHKD = (decimal)wCapitalHKD;

                //_rtn = ((wWrittenLang == "HKG" || wWrittenLang == "CHN") ? wCapitalCurrCodeCName : wCapitalCurrCode) + " " +
                //        Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //        ((wCapitalCurrCode != "HKD") ? " (<txtHKD> " +
                //        Func.FormatAmtWithBillionString(Func.GetValueByBase(wCapitalHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + ")" :"");
                _rtn = (/*(wWrittenLang == "HKG" || wWrittenLang == "CHN") ? wCapitalCurrCodeCName : */wCapitalCurrCodeDisplay) + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                        ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + ")" : "");
                //_rtn = "<wtxt" + wCustCurrCode + ">" + " " +
                //        Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set { __wCapitalStr = value; }
        }

        private string __wManagementCapitalStr = "";

        public string wManagementCapitalStr {
            get {
                string _rtn = __wManagementCapitalStr;
                //decimal _capital = (decimal)wCapital;
                decimal _capital = (decimal)wCapitalThisGame;
                //decimal _capitalHKD = (decimal)wCapitalHKD_Comp;

                //_rtn = ((wWrittenLang == "HKG" || wWrittenLang == "CHN") ? wCapitalCurrCodeCName : wCapitalCurrCode) + " " +
                //       Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //       + ((wCapitalCurrCode != "HKD") ? " (<txtHKD> " +
                //       Func.FormatAmtWithBillionString(Func.GetValueByBase(wCapitalHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //       ")" :"");
                _rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + (wCapitalCurrCodeDisplay)
                       + ((wCapitalCurrCode != wCustCurrCode) ? "(" +
                       Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCustCurrCodeDisplay +
                       ")" : "");
                //_rtn = "<wtxt" + wCustCurrCode + ">" + " " +
                //        Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set { __wManagementCapitalStr = value; }
        }

        /// <summary>

        private string __wAddCapitalStr;

        public string wAddCapitalStr {
            get {
                string _rtn = __wAddCapitalStr;
                decimal _capital = (decimal)wCapital;
                decimal _capitalHKD = (decimal)wCapitalHKD;
                decimal _addCapital = 0;
                decimal _addCapitalHKD = 0;

                _capital = _capital - (decimal)wCapitalTempSMS;
                _capitalHKD = Math.Round(_capital *
                    (((decimal)wCapitalFxRate == 0) ? 1 : (decimal)wCapitalFxRate) *
                    (((decimal)wCustFxRate == 0) ? 1 : (decimal)wCustFxRate) /
                    (((decimal)wCapitalFxRateDiv == 0) ? 1 : (decimal)wCapitalFxRateDiv) /
                    (((decimal)wCustFxRateDiv == 0) ? 1 : (decimal)wCustFxRateDiv), 0);

                _addCapital = (decimal)wCapitalTempSMS;
                _addCapitalHKD = Math.Round(_addCapital *
                    (((decimal)wCapitalFxRate == 0) ? 1 : (decimal)wCapitalFxRate) *
                    (((decimal)wCustFxRate == 0) ? 1 : (decimal)wCustFxRate) /
                    (((decimal)wCapitalFxRateDiv == 0) ? 1 : (decimal)wCapitalFxRateDiv) /
                    (((decimal)wCustFxRateDiv == 0) ? 1 : (decimal)wCustFxRateDiv), 0);

                _rtn = (/*(wWrittenLang == "HKG" || wWrittenLang == "CHN") ? wCapitalCurrCodeCName : */wCapitalCurrCodeDisplay) + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         "+" +
                         Func.FormatAmtWithBillionString(Func.GetValueByBase(_addCapital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                        //((wCapitalCurrCode != "HKD") ? " (<wtxtHKD> " +
                        //Func.FormatAmtWithBillionString(Func.GetValueByBase(_capitalHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                        // "+" +
                        //Func.FormatAmtWithBillionString(Func.GetValueByBase(_addCapitalHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                        // ")" :"") +
                        ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                        "+" +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(_addCapital) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         ")" : "") +
                        ((wCapitalTempRemark != "") ? Environment.NewLine + " (<wtxtTableBalRemark>:" + wCapitalTempRemark + ")" : "");
                return _rtn;
            }
            set { __wAddCapitalStr = value; }
        }

        private string __wManagementAddCapitalStr = "";

        public string wManagementAddCapitalStr {
            get {
                string _rtn = __wManagementAddCapitalStr;
                decimal _capital = (decimal)wCapital;

                decimal _capitalHKD_Comp = (decimal)wCapitalHKD_Comp;
                decimal _addCapital = 0;
                decimal _addCapitalHKD_Comp = 0;

                _capital = _capital - (decimal)wCapitalTempSMS;

                _capitalHKD_Comp = Math.Round(_capital *
                    (((decimal)wCapitalToCompFxRate == 0) ? 1 : (decimal)wCapitalToCompFxRate) *
                    (((decimal)wCustToCompFxRate == 0) ? 1 : (decimal)wCustToCompFxRate) /
                    (((decimal)wCapitalToCompFxRateDiv == 0) ? 1 : (decimal)wCapitalToCompFxRateDiv) /
                    (((decimal)wCustToCompFxRateDiv == 0) ? 1 : (decimal)wCustToCompFxRateDiv), 0);
                _addCapital = (decimal)wCapitalTempSMS;

                _addCapitalHKD_Comp = Math.Round(_addCapital *
                    (((decimal)wCapitalToCompFxRate == 0) ? 1 : (decimal)wCapitalToCompFxRate) *
                    (((decimal)wCustToCompFxRate == 0) ? 1 : (decimal)wCustToCompFxRate) /
                    (((decimal)wCapitalToCompFxRateDiv == 0) ? 1 : (decimal)wCapitalToCompFxRateDiv) /
                    (((decimal)wCustToCompFxRateDiv == 0) ? 1 : (decimal)wCustToCompFxRateDiv), 0);

                _rtn = (/*(wWrittenLang == "HKG" || wWrittenLang == "CHN") ? wCapitalCurrCodeCName : */wCapitalCurrCodeDisplay) + " " +
                         Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         "+" +
                         Func.FormatAmtWithBillionString(Func.GetValueByBase(_addCapital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         //((wCapitalCurrCode != "HKD") ? " (<wtxtHKD> " +
                         //Func.FormatAmtWithBillionString(Func.GetValueByBase(_capitalHKD_Comp), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         //"+" +
                         //Func.FormatAmtWithBillionString(Func.GetValueByBase(_addCapitalHKD_Comp), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         //")" :"") +
                         ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                         Func.FormatAmtWithBillionString(Func.GetValueByBase(_capital) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         "+" +
                         Func.FormatAmtWithBillionString(Func.GetValueByBase(_addCapital) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         ")" : "") +
                         ((wCapitalTempRemark != "") ? Environment.NewLine + " (<wtxtTableBalRemark>:" + wCapitalTempRemark + ")" : "");

                return _rtn;
            }
            set { __wManagementAddCapitalStr = value; }
        }

        /// </summary>

        private string __wExangeRateStr = "";

        public string wExangeRateStr {
            get {
                string _rtn = __wExangeRateStr;
                string _exchangeRate = "", _exchangeRate2 = "", _exchangeRateDiv = "", _exchangeRate2Div = "";
                _exchangeRate = _exchangeRate + (_exchangeRate == "" ?
                                                (((decimal)wCapitalFxRate == 0 || (decimal)wCapitalFxRate == 1) ? "" :
                                                ((decimal)wCapitalFxRate).ToString("#,##0.####")) : "");
                _exchangeRateDiv = _exchangeRateDiv + (_exchangeRateDiv == "" ?
                                    (((decimal)wCapitalFxRateDiv == 0 || (decimal)wCapitalFxRateDiv == 1) ? "" :
                                    ((decimal)wCapitalFxRateDiv).ToString("#,##0.####")) : "");
                _exchangeRate2 = _exchangeRate2 + (_exchangeRate2 == "" ?
                                    (((decimal)wCustFxRate == 0 || (decimal)wCustFxRate == 1) ? "" :
                                    ((decimal)wCustFxRate).ToString("#,##0.####")) : "");
                _exchangeRate2Div = _exchangeRate2Div + (_exchangeRate2Div == "" ?
                                    (((decimal)wCustFxRateDiv == 0 || (decimal)wCustFxRateDiv == 1) ? "" :
                                    ((decimal)wCustFxRateDiv).ToString("#,##0.####")) : "");

                if (_exchangeRate == "" && _exchangeRate2 == "" && _exchangeRateDiv == "" && _exchangeRate2Div == "") {
                    return "";
                } else {
                    if (wCapitalCurrCode != wCustCurrCode /*&& wCustCurrCode != "HKD"*/) {
                        //  匯率:1坡幣=5.4人民幣(人民幣匯率0.791)
                        _rtn = Environment.NewLine + "<wtxtExchangeRate>:" +
                            (string.IsNullOrEmpty(_exchangeRateDiv) ? "1" : _exchangeRateDiv) + " " + (/*(wWrittenLang == "HKG" || wWrittenLang == "CHN") ? wCapitalCurrCodeCName : */wCapitalCurrCodeDisplay)
                            + "=" + (string.IsNullOrEmpty(_exchangeRate) ? "1" : _exchangeRate) + " " + (/*(wWrittenLang == "HKG" || wWrittenLang == "CHN") ? wCustCurrCodeCName : */wCustCurrCodeDisplay) +
                            "(" + (/*(wWrittenLang == "HKG" || wWrittenLang == "CHN") ? wCustCurrCodeCName : */wCustCurrCodeDisplay) + "<wtxtExchangeRate>" + _exchangeRate2 + ")";
                    }
                    //else {
                    //    _rtn = ((wWrittenLang == "HKG" || wWrittenLang == "CHN") ? wCapitalCurrCodeCName : wCapitalCurrCode) + "<wtxtChange>" + ((wWrittenLang == "HKG" || wWrittenLang == "CHN") ? "<wtxtHKD>" :"HKD") + ":" +
                    //        (_exchangeRate == "" ? _exchangeRate2 : _exchangeRate) + Environment.NewLine;
                    //}
                    return _rtn;
                }
            }
            set { __wExangeRateStr = value; }
        }

        private string __wWinLossStr = "";

        public string wWinLossStr {
            get {
                string _rtn = __wWinLossStr;
                if (wWinLoss > 0) {
                    _rtn = "<wtxtthisCustWin>:";
                } else {
                    _rtn = "<wtxtthisCustLoss>:";
                }

                //_rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //         " " + ((wCapitalCurrCode != "HKD") ? "(<wtxtHKD> " +
                //         Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLossHKD ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //         ")" :"");
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                        " " + ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLossHKD ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                        ")" : "");
                return _rtn;
            }
            set { __wWinLossStr = value; }
        }

        private string __wWinLossOpenContStr = "";

        public string wWinLossOpenContStr {
            get {
                string _rtn = __wWinLossOpenContStr;
                if (wBFWinLossTotal > 0) {
                    _rtn = "<wtxtTotalCustRollingWin>:";
                } else {
                    _rtn = "<wtxtTotalCustRollingLoss>:";
                }

                //_rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //      + " " +
                //      ((wCapitalCurrCode != "HKD") ? "(<wtxtHKD> " +
                //      Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotalHKD)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //      + ")" :"");
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                        + " " +
                        ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                        + ")" : "");
                return _rtn;
            }
            set { __wWinLossOpenContStr = value; }
        }

        private string __wManagementWinLossOpenContStr = "";

        public string wManagementWinLossOpenContStr {
            get {
                string _rtn = __wManagementWinLossOpenContStr;
                if (wBFWinLossTotal > 0) {
                    _rtn = "<wtxtTotalCustRollingWin>:";
                } else {
                    _rtn = "<wtxtTotalCustRollingLoss>:";
                }

                //_rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //          + " " +
                //         ((wCapitalCurrCode != "HKD") ? "(" +
                //       "<wtxtHKD> " +
                //       Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotalHKD_Comp)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //       + ")" :"");
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                          + " " +
                         ((wCapitalCurrCode != wCustCurrCode) ? "(" +
                       wCustCurrCodeDisplay + " " +
                       Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                       + ")" : "");
                return _rtn;
            }
            set { __wManagementWinLossOpenContStr = value; }
        }

        private string __wWinLossAddCapitalStr = "";

        public string wWinLossAddCapitalStr {
            get {
                string _rtn = __wWinLossAddCapitalStr;
                if (wBFWinLossTotal > 0) {
                    _rtn = "<wtxtTotalCustRollingWin>:";
                } else {
                    _rtn = "<wtxtTotalCustRollingLoss>:";
                }

                //_rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //      + " " +
                //      ((wCapitalCurrCode != "HKD") ? "(<wtxtHKD> " +
                //      Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotalHKD)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //      + ")" :"");
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                      + " " +
                      ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                      Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                      + ")" : "");
                return _rtn;
            }
            set { __wWinLossAddCapitalStr = value; }
        }

        private string __wManagementWinLossAddCapitalStr = "";

        public string wManagementWinLossAddCaptialStr {
            get {
                string _rtn = __wManagementWinLossAddCapitalStr;
                if (wBFWinLossTotal > 0) {
                    _rtn = "<wtxtTotalCustRollingWin>:";
                } else {
                    _rtn = "<wtxtTotalCustRollingLoss>:";
                }

                //_rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //          + " " +
                //         ((wCapitalCurrCode != "HKD") ? "(" +
                //       "<wtxtHKD> " +
                //       Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotalHKD_Comp)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //       + ")" :"");
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                        + " " +
                          ((wCapitalCurrCode != wCustCurrCode) ? "(" +
                        wCustCurrCodeDisplay + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wBFWinLossTotal ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                        + ")" : "");
                return _rtn;
            }
            set { __wManagementWinLossAddCapitalStr = value; }
        }

        private string __wWinLossCloseContStr = "";

        public string wWinLossCloseContStr {
            get {
                string _rtn = __wWinLossCloseContStr;
                if (wWinLoss > 0) {
                    _rtn = "<wtxtthisCustWin>:";
                } else {
                    _rtn = "<wtxtthisCustLoss>:";
                }
                decimal _winlossTotAmt = (decimal)wWinLoss + (decimal)wBFWinLossTotal;
                //_rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //         ((wCapitalCurrCode != "HKD") ? "(<wtxtHKD> " +
                //        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLossHKD ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //         ")" :"");
                //_rtn += Environment.NewLine +
                //        ((_winlossTotAmt > 0) ? "<wtxtTotalCustRollingWin>" :"<wtxtTotalCustRollingLoss>") + ":" +
                //        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(_winlossTotAmt)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //       ((wCapitalCurrCode != "HKD") ? "(" +
                //        "<wtxtHKD>" + " " +
                //        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wTotWinLossHKD)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //         ")" :"");
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         ")" : "");
                _rtn += Environment.NewLine +
                        ((_winlossTotAmt > 0) ? "<wtxtTotalCustRollingWin>" : "<wtxtTotalCustRollingLoss>") + ":" +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(_winlossTotAmt)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                       ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(_winlossTotAmt)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         ")" : "");
                return _rtn;
            }
            set { __wWinLossCloseContStr = value; }
        }

        private string __wManagementWinLossCloseContStr = "";

        public string wManagementWinLossCloseContStr {
            get {
                string _rtn = __wManagementWinLossCloseContStr;
                if (wWinLoss > 0) {
                    _rtn = "<wtxtthisCustWin>:";
                } else {
                    _rtn = "<wtxtthisCustLoss>:";
                }
                decimal _winlossTotAmt = (decimal)wWinLoss + (decimal)wBFWinLossTotal;
                //_rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //         ((wCapitalCurrCode != "HKD") ? "(<wtxtHKD> " +
                //         Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLossHKD_Comp ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //         ")" :"");
                //_rtn += Environment.NewLine + ((_winlossTotAmt > 0) ? "<wtxtTotalCustRollingWin>" :"<wtxtTotalCustRollingLoss>") + ":" +
                //        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(_winlossTotAmt)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //         ((wCapitalCurrCode != "HKD") ? "(" +
                //        "<wtxtHKD> " +
                //        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wTotWinLossHKD_Comp)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //        + ")" :"");
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                        ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                        ")" : "");
                _rtn += Environment.NewLine + ((_winlossTotAmt > 0) ? "<wtxtTotalCustRollingWin>" : "<wtxtTotalCustRollingLoss>") + ":" +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(_winlossTotAmt)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                         ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCodeDisplay + " " +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(_winlossTotAmt)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                        + ")" : "");
                return _rtn;
            }
            set { __wManagementWinLossCloseContStr = value; }
        }

        private string __wThisWinLossCloseStr = "";

        public string wThisWinLossCloseContStr {
            get {
                string _rtn = __wThisWinLossCloseStr;
                if (wWinLoss > 0) {
                    _rtn = "<wtxtthisCustWin>:";
                } else {
                    _rtn = "<wtxtthisCustLoss>:";
                }
                decimal _winlossTotAmt = (decimal)wWinLoss + (decimal)wBFWinLossTotal;
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCapitalCurrCodeDisplay +
                         ((wCapitalCurrCode != wCustCurrCode) ? "(" +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCustCurrCodeDisplay +
                         ")" : "");
                return _rtn;
            }
            set { __wThisWinLossCloseStr = value; }
        }

        private string __wThisRollingCloseStr = "";
        public string wThisRollingCloseStr {
            get {
                string _rtn = __wThisRollingCloseStr;
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wRolling)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCapitalCurrCodeDisplay +
                         ((wCapitalCurrCode != wCustCurrCode) ? "(" +
                        Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wRolling)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCustCurrCodeDisplay +
                         ")" : "");
                return _rtn;
            }
            set { __wThisRollingCloseStr = value; }
        }

        private string __wTotalWinLossCloseStr = "";

        public string wTotalWinLossCloseContStr {
            get {
                string _rtn = "";

                decimal _winlossTotAmt = (decimal)wWinLoss + (decimal)wBFWinLossTotal;

                _rtn += ((_winlossTotAmt > 0) ? "<wtxtTotalCustRollingWin>" : "<wtxtTotalCustRollingLoss>") + ":" +
                       Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(_winlossTotAmt)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCapitalCurrCodeDisplay +
                      ((wCapitalCurrCode != wCustCurrCode) ? "(" +
                       Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(_winlossTotAmt)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCustCurrCodeDisplay +
                        ")" : "");
                return _rtn;
            }
            set { __wTotalWinLossCloseStr = value; }
        }

        private string __wTakeCashClose = "";

        public string wTakeCashClose {
            get {
                string _rtn = __wTakeCashClose;
                //if (wCapitalCurrCode == "HKD") {
                //    //_t.wMessage = _t.wMessage.Replace("<txtTakeCash>", getMessageByItemCode("txtTakeCash", _t.wWrittenLang) + ":"
                //    //    + (((decimal)_frStatusCust.wCashOut) / AcsUtils.AmtBase()).ToString("#,##0.####"));
                //    if (wCashOut != 0) {
                //        _rtn = Environment.NewLine + "<wtxtTakeCash>" + ":" +
                //             Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wCashOut ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //            + Environment.NewLine;
                //    } else {
                //        _rtn = "";
                //    }
                //} else {
                //    if (wCashOutHKD != 0) {
                //        _rtn = "<wtxtTakeCash>" + ":"
                //            + wCapitalCurrCode + " "
                //             + Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wCashOut ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                //            //(((decimal)_frStatusCust.wCashOut) / AcsUtils.AmtBase()).ToString("#,##0.####")
                //            + " (" + wCustCurrCode + " " +
                //             Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wCashOut ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')

                //            + ")" + Environment.NewLine;
                //    } else {
                //        _rtn = "";
                //    }
                //}

                _rtn = ((wTotCashOut != 0) ? (Environment.NewLine + "<wtxtTakeCashTot>:" +
                Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wTotCashOut ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCapitalCurrCodeDisplay +
                 "(" +
                Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wTotCashOut ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCustCurrCodeDisplay +
                 ")") : "");
                return _rtn;
            }
            set { __wTakeCashClose = value; }
        }

        private string __wTakeCashCloseCont = "";

        public string wTakeCashCloseCont {
            get {
                string _rtn = __wTakeCashCloseCont;
                if (wTotCashOutHKD != 0) {
                    //_rtn = ((wCashOutHKD != 0) ? ("<wtxtTakeCash>:" +
                    //        wCapitalCurrCode + " " +
                    //       Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wCashOut ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                    //        " (" + wCustCurrCode + " " +
                    //       Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wCashOut ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                    //        ")" + Environment.NewLine) :"") + "<wtxtTakeCashTot>:" +
                    //       wCapitalCurrCode + " " +
                    //       Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wTotCashOut ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                    //        " (" + wCustCurrCode + " " +
                    //       Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wTotCashOut ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                    //        ")" + Environment.NewLine;
                    _rtn = ((wTotCashOut != 0) ? (Environment.NewLine + "<wtxtTakeCashTot>:" +
                           Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wTotCashOut ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCapitalCurrCodeDisplay +
                            "(" +
                           Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wTotCashOut ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCustCurrCodeDisplay +
                            ")") : "");
                } else {
                    _rtn = "";
                }
                return _rtn;
            }
            set { __wTakeCashCloseCont = value; }
        }

        private string __wCapitalLst;
        public string wCapitalLst {
            get {
                string _rtn = "";
                if (wForeignTranDtlLst.Count > 0) {
                    foreach (SMSForeignTranDtlModel foreignTranDtl in wForeignTranDtlLst) {
                        //if (foreignTranDtl.wSeqNo != wSeqNo || wStatusForeign == "11") {
                        ////Old
                        //_rtn += (string.IsNullOrEmpty(_rtn) ? "" :"\r\n")
                        //    + "<wtxtSeqS>" + foreignTranDtl.wSeqNo + "<wtxtSeqE>:"
                        //    + "<wtxtCapital>" + Func.FormatAmtWithBillionString(Func.GetValueByBase(foreignTranDtl.wCapitalThisGame), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                        //    + " " + (foreignTranDtl.wWinLoss > 0 ? "<wtxtCustWin>" :"<wtxtCustLoss>") + ":"
                        //    + Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(foreignTranDtl.wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');

                        //New OP#6012
                        _rtn += (string.IsNullOrEmpty(_rtn) ? "" : "\r\n")
                            + foreignTranDtl.wDate.ToString(ConstantString.STR_DATE)
                            + " " + (foreignTranDtl.wWinLoss > 0 ? "<wtxtForeignCustWin>" : "<wtxtForeignCustLoss>") + ":"
                            + Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(foreignTranDtl.wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                            + " <wtxtForeignRolling>:" + Func.FormatAmtWithBillionString(Func.GetValueByBase(foreignTranDtl.wRolling), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                        //}
                    }
                }
                return _rtn;
            }
            set { __wCapitalLst = value; }
        }

        public List<SMSForeignTranDtlModel> wForeignTranDtlLst { get; set; }

        private string __wNewAddCapital = "";
        public string wNewAddCapital {
            get {
                string _rtn = "";

                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wCapitalTempSMS)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                //+ ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCode + " " +
                //    Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //     ")" :"");
                return _rtn;
            }
            set { __wNewAddCapital = value; }
        }

        private string __wNewNetCapital = "";
        public string wNewNetCapital {
            get {
                string _rtn = "";

                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wCapitalThisGame - wCapitalTempSMS)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCapitalCurrCodeDisplay
                    + ((wCapitalCurrCode != wCustCurrCode) ? "(" +
                    Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wCapitalThisGame - wCapitalTempSMS)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCustCurrCodeDisplay +
                    ")" : "");
                //+ ((wCapitalCurrCode != wCustCurrCode) ? "(" + wCustCurrCode + " " +
                //    Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wWinLoss)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') +
                //     ")" :"");
                return _rtn;
            }
            set { __wNewNetCapital = value; }
        }

        private string __wNewTtlRolling;
        public string wNewTtlRolling {
            get {
                string _rtn = "";

                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wRolling + wBFRollingTotal ?? 0)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCapitalCurrCodeDisplay
                + ((wCapitalCurrCode != wCustCurrCode) ? "(" +
                    Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wRolling + wBFRollingTotal ?? 0)) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCustCurrCodeDisplay +
                     ")" : "");
                return _rtn;
            }
            set { __wNewTtlRolling = value; }
        }

        private string __wOnTableAmtStr;
        public string wOnTableAmtStr {
            get {
                decimal _wTotalWinLoss = decimal.Zero;
                foreach (SMSForeignTranDtlModel foreignTranDtl in wForeignTranDtlLst) {
                    _wTotalWinLoss += foreignTranDtl.wWinLoss;
                }

                string _rtn = "";
                _rtn += Func.FormatAmtWithBillionString(Func.GetValueByBase(Math.Abs(wCapitalThisGame + _wTotalWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set { __wOnTableAmtStr = value; }
        }

        public string wCRMAgentIdentity { get; set; }
        public string wCRMAgentIdentityStr {
            get {
                //var _rtnStr = string.IsNullOrEmpty(wAgentType) ? "" :"<wtxtCustAgentType_" + wAgentType + ">";
                return "<wtxtSysIdentity>" + "：" + "<wtxtCRMAgentIdentity_" + wCRMAgentIdentity + ">";
            }
            set { wCRMAgentIdentityStr = value; }
        }

        public bool wResend { get; set; }

    }
}