using System;
using System.Runtime.Serialization;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Models.SMS {
    [DataContract]
    public class SMSOperateCustStatusModel {
        [DataMember]
        public string wOperateCompany { get; set; }
        [DataMember]
        public string wOperateStatus { get; set; }
        [DataMember]
        public string wStatusOperate { get; set; }
        [DataMember]
        public System.Nullable<int> wSeqNo { get; set; }
        [DataMember]
        public System.Nullable<int> wSectionNo { get; set; }
        [DataMember]
        public System.Nullable<int> wTotSectionNo { get; set; }
        [DataMember]
        public string wAgentCode_Display { get; set; }

        private string __wAgentCName;
        [DataMember]
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }
        [DataMember]
        public string wAgentCodeIn { get; set; }
        [DataMember]
        public string wIntroAgentCode_Display { get; set; }

        private string __wIntroAgentCName;
        [DataMember]
        public string wIntroAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wIntroAgentCName);
            }
            set {
                __wIntroAgentCName = value;
            }
        }
        [DataMember]
        public string wIntroducerCodeIn { get; set; }
        [DataMember]
        public long wCustomerRID { get; set; }
        [DataMember]
        public string wGameSite { get; set; }
        [DataMember]
        public string wGameSiteName { get; set; }
        [DataMember]
        public string wTableName { get; set; }
        [DataMember]
        public int? wSeatID { get; set; }
        [DataMember]
        public string wRefNo { get; set; }

        private string __wCustCName;
        [DataMember]
        public string wCustCName {
            get {
                return Utils.GetSMSMaskClientName(__wCustCName, true);
            }
            set {
                __wCustCName = value;
            }
        }
        [DataMember]
        public string wCapitalCurrCode { get; set; }
        [DataMember]
        public string wCapitalCurrCodeCName { get; set; }
        [DataMember]
        public decimal wCapitalFxRate { get; set; }
        [DataMember]
        public decimal wCapitalFxRateDiv { get; set; }
        [DataMember]
        public string wCustCurrCode { get; set; }
        [DataMember]
        public string wCustCurrCodeCName { get; set; }
        [DataMember]
        public decimal wCustFxRate { get; set; }
        [DataMember]
        public decimal wCustFxRateDiv { get; set; }
        [DataMember]
        public decimal wCapitalToCompFxRate { get; set; }
        [DataMember]
        public decimal wCapitalToCompFxRateDiv { get; set; }
        [DataMember]
        public decimal wCustToCompFxRate { get; set; }
        [DataMember]
        public decimal wCustToCompFxRateDiv { get; set; }
        [DataMember]
        public decimal wCapital { get; set; }
        [DataMember]
        public decimal wOnTableCapitalAmt { get; set; }
        [DataMember]
        public decimal wRolling { get; set; }
        [DataMember]
        public decimal wWinLoss { get; set; }
        [DataMember]
        public decimal wRollingHKD { get; set; }
        [DataMember]
        public decimal wCapitalHKD { get; set; }
        [DataMember]
        public decimal wOnTableCapitalAmtHKD { get; set; }
        [DataMember]
        public decimal wWinLossHKD { get; set; }
        [DataMember]
        public string wHaveExchangeDiff { get; set; }
        [DataMember]
        public decimal wRollingHKD_Comp { get; set; }
        [DataMember]
        public decimal wCapitalHKD_Comp { get; set; }
        [DataMember]
        public decimal wWinLossHKD_Comp { get; set; }
        [DataMember]
        public decimal wAmount { get; set; }
        [DataMember]
        public string wCompPortion { get; set; }
        [DataMember]
        public decimal wMutiplyPercentage { get; set; }
        [DataMember]
        public decimal wCommRate { get; set; }
        [DataMember]
        public string wPlayType { get; set; }
        [DataMember]
        public decimal wOpenBalance { get; set; }
        [DataMember]
        public string wOpenBalanceRemark { get; set; }
        [DataMember]
        public decimal wCapitalTempSMS { get; set; }
        [DataMember]
        public string wGunterLogin { get; set; }
        [DataMember]
        public string wGunterPassword { get; set; }
        [DataMember]
        public string wExternalAgentCodeName { get; set; }
        [DataMember]
        public string wFollowStaff { get; set; }
        [DataMember]
        public string wCapitalTempRemark { get; set; }
        [DataMember]
        public decimal wTotalRolling { get; set; }
        [DataMember]
        public decimal wTotalRollingHKD { get; set; }
        [DataMember]
        public decimal wTotalWinLoss { get; set; }
        [DataMember]
        public decimal wTotalWinLossHKD { get; set; }
        [DataMember]
        public decimal wTotalRollingHKD_Comp { get; set; }
        [DataMember]
        public decimal wTotalWinLossHKD_Comp { get; set; }
        [DataMember]
        public decimal wCompCommRate { get; set; }
        [DataMember]
        public string wType { get; set; }
        [DataMember]
        public long wUpdByRowID { get; set; }
        [DataMember]
        public string wUpdBy { get; set; }
        [DataMember]
        public string wUsrId { get; set; }
        [DataMember]
        public decimal wBFRollingTotal { get; set; }
        [DataMember]
        public decimal wBFWinLossTotal { get; set; }
        [DataMember]
        public decimal wBFWinLossTotalHKD { get; set; }
        [DataMember]
        public decimal wBFWinLossTotalHKD_Comp { get; set; }
        [DataMember]
        public decimal wRealWinLossHKD_CustSettle { get; set; }
        [DataMember]
        public string wRemark { get; set; }
        [DataMember]
        public string wCapitalTempSMSStr { get; set; }
        [DataMember]
        public string wSettleCurrCode { get; set; }
        [DataMember]
        public string wSettleCurrCodeCName { get; set; }
        [DataMember]
        public string wWrittenLang { get; set; }
        //private string __wCapitalStr = "";
        //[DataMember]
        //public string wCapitalStr {
        //    get {
        //        string _rtn = __wCapitalStr;
        //        _rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(wCapital), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'N');
        //                //+ ((wCapitalCurrCode != wCustCurrCode) ? " (" + wCustCurrCode + " " +
        //                //Func.FormatAmtWithBillionString(Func.GetValueByBase(wCapital) * wCapitalFxRate / wCapitalFxRateDiv, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'N') + ")" : "");
        //        return _rtn;
        //    }
        //    set { __wCapitalStr = value; }
        //}
        [DataMember]
        public decimal wTotCapitalTempSMS { get; set; }
        [DataMember]
        public string wCapitalSMSStr { get; set; }
        [DataMember]
        public string wCapitalSMS_HKDStr { get; set; }
        [DataMember]
        public string wCapitalSMS_HKD_CompStr { get; set; }
        [DataMember]
        public string wOpenAmountSMSStr { get; set; }
        [DataMember]
        public string wOpenAmountSMS_HKDStr { get; set; }
        [DataMember]
        public string wOpenAmountSMS_HKD_CompStr { get; set; }

        [DataMember]
        public int wRecipientType { get; set; }

        [DataMember]
        public bool wIsNeedSend { get; set; }
        [DataMember]
        public bool wIsNeedSendAdmin { get; set; }

        [DataMember]
        public string wIsNewOpen { get; set; }

        [DataMember]
        public string wIsOpsMan { get; set; }//2017-11-15 R#39820,營運管理層訊息發送到OpsMAN（營運幫SunPeople）

        [DataMember]
        public string wExchangeRateStr {
            get {
                //Copy from Rollex\Views\Popup\PopupSMSPreview.xaml.cs  line 1001
                // Exchange Rate
                string _exchangeRate = "", _exchangeRate2 = "";
                string _introducerExchangeExpress, _shareExchangeExpress, _managementExchangeExpress;
                if (wCapitalCurrCode == "HKD" && wCustCurrCode == "HKD") {
                    _introducerExchangeExpress = _shareExchangeExpress = _managementExchangeExpress = "";
                } else {
                    // Customer Exchange Rate
                    _exchangeRate = _exchangeRate + (_exchangeRate == "" ?
                                        (((decimal)wCapitalFxRate == 0 || (decimal)wCapitalFxRate == 1) ? "" :
                                        ((decimal)wCapitalFxRate).ToString("#,##0.####")) : "");
                    _exchangeRate = _exchangeRate + (_exchangeRate == "" ?
                                        (((decimal)wCapitalFxRateDiv == 0 || (decimal)wCapitalFxRateDiv == 1) ? "" :
                                        ((decimal)wCapitalFxRateDiv).ToString("#,##0.####")) : "");
                    _exchangeRate2 = _exchangeRate2 + (_exchangeRate2 == "" ?
                                        (((decimal)wCustFxRate == 0 || (decimal)wCustFxRate == 1) ? "" :
                                        ((decimal)wCustFxRate).ToString("#,##0.####")) : "");
                    _exchangeRate2 = _exchangeRate2 + (_exchangeRate2 == "" ?
                                        (((decimal)wCustFxRateDiv == 0 || (decimal)wCustFxRateDiv == 1) ? "" :
                                        ((decimal)wCustFxRateDiv).ToString("#,##0.####")) : "");
                    if (_exchangeRate == "" && _exchangeRate2 == "") {
                        _introducerExchangeExpress = _shareExchangeExpress = _managementExchangeExpress = "";
                    } else {
                        if (wCapitalCurrCode != wCustCurrCode && wCustCurrCode != "HKD") {
                            //  匯率:1坡幣=5.4人民幣(人民幣匯率0.791)
                            _introducerExchangeExpress = Lang.txtRate + ": " +
                                "1" + wCapitalCurrCodeCName + "=" + _exchangeRate + wCustCurrCodeCName +
                                " (" + wCustCurrCodeCName + Lang.txtRate + _exchangeRate2 + ")" + Environment.NewLine;
                        } else {
                            _introducerExchangeExpress = Lang.txtRate + ": " +
                                (_exchangeRate == "" ? _exchangeRate2 : _exchangeRate) + Environment.NewLine;
                        }
                        _shareExchangeExpress = _managementExchangeExpress = _introducerExchangeExpress;
                    }
                    // 食貨公司 Exchange Rate
                    if (wHaveExchangeDiff == "Y") {
                        _exchangeRate = _exchangeRate2 = "";
                        _exchangeRate = _exchangeRate + (_exchangeRate == "" ?
                                            (((decimal)wCapitalToCompFxRate == 0 || (decimal)wCapitalToCompFxRate == 1) ? "" :
                                            ((decimal)wCapitalToCompFxRate).ToString("#,##0.####")) : "");
                        _exchangeRate = _exchangeRate + (_exchangeRate == "" ?
                                            (((decimal)wCapitalToCompFxRateDiv == 0 || (decimal)wCapitalToCompFxRateDiv == 1) ? "" :
                                            ((decimal)wCapitalToCompFxRateDiv).ToString("#,##0.####")) : "");
                        _exchangeRate2 = _exchangeRate2 + (_exchangeRate2 == "" ?
                                            (((decimal)wCustToCompFxRate == 0 || (decimal)wCustToCompFxRate == 1) ? "" :
                                            ((decimal)wCustToCompFxRate).ToString("#,##0.####")) : "");
                        _exchangeRate2 = _exchangeRate2 + (_exchangeRate2 == "" ?
                                            (((decimal)wCustToCompFxRateDiv == 0 || (decimal)wCustToCompFxRateDiv == 1) ? "" :
                                            ((decimal)wCustToCompFxRateDiv).ToString("#,##0.####")) : "");
                        if (_exchangeRate != "" || _exchangeRate2 != "") {
                            if (wCapitalCurrCode != wCustCurrCode && wCustCurrCode != "HKD") {
                                //  匯率:1坡幣=5.4人民幣(人民幣匯率0.791)
                                _shareExchangeExpress = Lang.txtRate + ": " +
                                    "1" + wCapitalCurrCodeCName + "=" + _exchangeRate + wCustCurrCodeCName +
                                    " (" + wCustCurrCodeCName + Lang.txtRate + _exchangeRate2 + ")" + Environment.NewLine;
                                _managementExchangeExpress = _managementExchangeExpress + Lang.txtRate + "2: " +
                                    "1" + wCapitalCurrCodeCName + "=" + _exchangeRate + wCustCurrCodeCName +
                                    " (" + wCustCurrCodeCName + Lang.txtRate + _exchangeRate2 + ")" + Environment.NewLine;
                            } else {
                                _shareExchangeExpress = Lang.txtRate + ": " +
                                    (_exchangeRate == "" ? _exchangeRate2 : _exchangeRate) + Environment.NewLine;
                                _managementExchangeExpress = _managementExchangeExpress + Lang.txtRate + ": " +
                                    (_exchangeRate == "" ? _exchangeRate2 : _exchangeRate) + Environment.NewLine;
                            }
                        }
                    }

                }

                if (wRecipientType == 5) {
                    return _managementExchangeExpress;
                } else if (wRecipientType == 3) {
                    return _introducerExchangeExpress;
                } else {
                    return _introducerExchangeExpress;
                }

            }
        }

        [DataMember]
        public string wCommType { get; set; }

        [DataMember]
        public decimal wComm { get; set; }

    }
}
