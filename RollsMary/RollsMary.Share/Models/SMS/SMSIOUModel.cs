using System;
using System.Collections.Generic;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class SMSIOUModel {
        public long rowID { get; set; }

        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wAgentCode { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentCodeInRoll { get; set; }

        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }


        public string wAgentLine { get; set; }

        public string wAgentStaff { get; set; }

        public decimal wAmount { get; set; }

        public decimal wAmount_ToNew { get; set; }

        public string wAuthByCName { get; set; }

        public string wAuthByUsrId { get; set; }

        private string __wBorrower;

        public string wBorrower {
            get {
                return Utils.GetSMSMaskClientName(__wBorrower);
            }
            set {
                __wBorrower = value;
            }
        }


        public string wBPlayAgentPortionStr { get; set; }

        public char wBPlayIsSecretPlay { get; set; }

        public string wBPlayRefNo { get; set; }

        public string wCageCName { get; set; }
        public string wCageEName { get; set; }

        public string wCageCodeIn { get; set; }

        public string wChqCodeIn { get; set; }

        public int wCompNo { get; set; }

        public char wCounter { get; set; }

        public int wCreditDay { get; set; }

        public DateTime wCurDateTime { get; set; }

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }

        public DateTime wDate { get; set; }

        public decimal wFreezeAmt { get; set; }

        public string wGuarantorCodeIn { get; set; }

        public decimal wIOUPenalty { get; set; }

        public string wIOUType { get; set; }

        public Nullable<DateTime> wLastSettleDate { get; set; }

        public string wLinkRefNo { get; set; }

        public string wLocationCName { get; set; }

        public string wLocationEName { get; set; }

        public string wLocationGrp { get; set; }

        public decimal wMarkerCageTotalAmount { get; set; }

        public decimal wMarkerCageTotalAmount_Cash { get; set; }

        public decimal wMarkerCageTotalAmount_Foreign { get; set; }

        public decimal wMarkerCageTotalAmount_Yellow { get; set; }

        public string wMarkerCageTotalAmountStr { get; set; }

        public decimal wMarkerTotalAmount { get; set; }

        public decimal wMarkerTotalAmount_Cash { get; set; }

        public decimal wMarkerTotalAmount_Foreign { get; set; }

        public decimal wMarkerTotalAmount_ForeignGrp { get; set; }

        public decimal wMarkerTotalAmount_Macau { get; set; }

        public decimal wMarkerTotalAmount_Yellow { get; set; }

        public string wMarkerTotalAmountStr { get; set; }

        public string wMarkerUpTotalAmountStr { get; set; }

        public Nullable<DateTime> wOrgDate { get; set; }

        public Nullable<decimal> wPenaltyRate { get; set; }

        public decimal wPenaltyRtnAmount { get; set; }

        public Nullable<long> wPenaltyRtnRid { get; set; }

        public string wPeriodCodeIn { get; set; }

        public string wReferRID { get; set; }

        public string wRefNo { get; set; }

        public string wRemark { get; set; }

        public string wReturnType { get; set; }

        public char wShift { get; set; }

        public char wStatus { get; set; }

        public Nullable<decimal> wTotSetAmt { get; set; }

        public string wTranType { get; set; }

        public Nullable<long> wUpdBy { get; set; }

        public string wUpdByCName { get; set; }

        public Nullable<DateTime> wUpdDt { get; set; }

        public decimal wUpFreezeAmt { get; set; }

        public string wUpLvAgentCode { get; set; }

        public Nullable<decimal> wUpLvMarkTotalAmount { get; set; }

        public decimal wUpMarkerTotalAmount { get; set; }

        public decimal wUpMarkerTotalAmount_Cash { get; set; }

        public decimal wUpMarkerTotalAmount_Foreign { get; set; }

        public decimal wUpMarkerTotalAmount_ForeignGrp { get; set; }

        public decimal wUpMarkerTotalAmount_Macau { get; set; }

        public decimal wUpMarkerTotalAmount_Yellow { get; set; }

        public string wUsrId { get; set; }

        public string wType { get; set; }

        public string wRemarkStr {
            //get {
            //    if (wBPlayIsSecretPlay == "Y" || (wRemark ?? "") == "") {
            //        return "--";
            //    }
            //    else {
            //        return wRemark;
            //    }
            //}
            //set { wRemarkStr = value; }
            get;
            set;
        }

        public int wRecordCount { get; set; }

        public string wIOURtnStr { get; set; }

        public string wWrittenLang { get; set; }

        public System.Nullable<long> wAuthBy { get; set; }

        public string wAuthCName { get; set; }

        public string wUserName { get; set; }

        public List<SMSCentreIOUAmountModel> wIOULst { get; set; }

        private decimal __wIOUAmountV2 = decimal.Zero;

        public decimal wIOUAmountV2 {
            get {
                decimal _rtn = decimal.Zero;
                foreach (SMSCentreIOUAmountModel result in wIOULst) {
                    _rtn += result.wAmount ?? decimal.Zero;
                }
                return _rtn;
            }
            set { __wIOUAmountV2 = value; }
        }

        private string __wIOUTranRtnStr = "";
        public string wIOUTranRtnStr {
            get {
                string _rtn = "";
                string _rtnIOU = "";
                string _rtnPenalty = "";
                int _rtnIOUCount = 0;
                int _rtnPenaltyCount = 0;
                if (wIOULst != null) {
                    if (wIOULst.Count > 0) {
                        _rtnIOU += "";
                        string _strReturnType = "";
                        string _PreReturnType = "";
                        foreach (SMSCentreIOUAmountModel result in wIOULst) {
                            if (result.wType == "") {
                                if (result.wReturnType == "M") _strReturnType = "<wtxtReturnType_M>";
                                else if (result.wReturnType == "C") _strReturnType = "<wtxtReturnType_C>";
                                else if (result.wReturnType == "R") _strReturnType = "<wtxtReturnType_R>";
                                else if (result.wReturnType == "W") _strReturnType = "<wtxtReturnType_W>";
                                else if (result.wReturnType == "S") _strReturnType = "<wtxtReturnType_S>";

                                if (string.IsNullOrEmpty(_strReturnType)) _strReturnType = "<wtxtReturnType_M>";

                            } else if (result.wType == "F") {
                                if (result.wReturnType == "M") _strReturnType = "<wtxtReturnType_M_Foreign>";
                                else if (result.wReturnType == "C") _strReturnType = "<wtxtReturnType_C_Foreign>";
                                else if (result.wReturnType == "R") _strReturnType = "<wtxtReturnType_R_Foreign>";
                                else if (result.wReturnType == "W") _strReturnType = "<wtxtReturnType_W_Foreign>";
                                else if (result.wReturnType == "S") _strReturnType = "<wtxtReturnType_S_Foreign>";

                                if (string.IsNullOrEmpty(_strReturnType)) _strReturnType = "<wtxtReturnType_M_Foreign>";
                            } else {
                                if (result.wReturnType == "M") _strReturnType = "<wtxtReturnType_M_Operation>";
                                else if (result.wReturnType == "C") _strReturnType = "<wtxtReturnType_C_Operation>";
                                else if (result.wReturnType == "R") _strReturnType = "<wtxtReturnType_R_Operation>";
                                else if (result.wReturnType == "W") _strReturnType = "<wtxtReturnType_W_Operation>";
                                else if (result.wReturnType == "S") _strReturnType = "<wtxtReturnType_S_Operation>";

                                if (string.IsNullOrEmpty(_strReturnType)) _strReturnType = "<wtxtReturnType_M_Operation>";
                            }
                            if (_strReturnType != _PreReturnType && _PreReturnType != "") {
                                _rtn += string.IsNullOrEmpty(_rtnIOU) ? "" : ((string.IsNullOrEmpty(_rtn) ? "" : "\r\n") + ((wIsVoid == "Y" && !wIsVoidRemark) ? "<wtxtCancel>" : "") + _PreReturnType);
                                _rtn += string.IsNullOrEmpty(_rtnIOU) ? "" : ("\r\n" + _rtnIOU);
                                _rtn += (string.IsNullOrEmpty(_rtnPenalty) ? "" : ((string.IsNullOrEmpty(_rtn) ? "" : "\r\n") + ((wIsVoid == "Y" && !wIsVoidRemark) ? "<wtxtCancel>" : "") + "<wtxtRtnPanaltyAmt>" + "\r\n" + _rtnPenalty));
                                _rtnIOU = "";
                                _rtnPenalty = "";
                                _PreReturnType = _strReturnType;
                            }
                            //<wtxtRtnPanaltyAmt>
                            if (result.wAmount > 0) {
                                _rtnIOU += (_rtnIOUCount > 0 ? "\r\n" : "") + Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(result.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + result.wCurrCodeDisplay;
                                _rtnIOUCount++;
                            }
                            if (result.wPenaltyRtnAmount > 0) {
                                _rtnPenalty += (_rtnPenaltyCount > 0 ? "\r\n" : "") + Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(result.wPenaltyRtnAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + result.wCurrCodeDisplay;
                                _rtnPenaltyCount++;
                            }
                        }
                        _rtn += string.IsNullOrEmpty(_rtnIOU) ? "" : ((string.IsNullOrEmpty(_rtn) ? "" : "\r\n") + ((wIsVoid == "Y" && !wIsVoidRemark) ? "<wtxtCancel>" : "") + _strReturnType + "：");
                        _rtn += string.IsNullOrEmpty(_rtnIOU) ? "" : _rtnIOU;
                        _rtn += (string.IsNullOrEmpty(_rtnPenalty) ? "" : ((string.IsNullOrEmpty(_rtn) ? "" : "\r\n") + ((wIsVoid == "Y" && !wIsVoidRemark) ? "<wtxtCancel>" : "") + "<wtxtRtnPanaltyAmt>" + "\r\n" + _rtnPenalty));

                    }
                }

                return _rtn;
            }
            set { __wIOUTranRtnStr = value ?? ""; }
        }
        private string __wRollBackRemark = "";
        public string wRollBackRemark {
            get {
                wIsVoidRemark = true;
                string rtnStr = "<wtxtSystemRollBack> [";
                if (wTranType.Contains("O")) {
                    rtnStr += " <wtxtWithdrawM> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wIOUAmountV2), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + wCurrCodeDisplay;
                } else if (!string.IsNullOrEmpty(wIOUTranRtnStr)) {
                    rtnStr += wIOUTranRtnStr;
                }
                wIsVoidRemark = false;
                return rtnStr + "]";
            }
            set { __wRollBackRemark = value; }
        }

        public string wIsVoid { get; set; }

        private bool __wIsVoidRemark { get; set; }

        public bool wIsVoidRemark {
            get {
                if (__wIsVoidRemark == null)
                    return false;
                return __wIsVoidRemark;
            }
            set { __wIsVoidRemark = value; }
        }

        public string wIOUSource { get; set; }

        public decimal wMaxIOUHoldAmt { get; set; }

        public List<SMSAgentFollowModel> wSMSAgentFollowList { get; set; }

        private string __wSMSAgentFollowStr = "";
        public string wSMSAgentFollowStr {
            get {
                string _rtnStr = "";

                if (wSMSAgentFollowList.Count > 0) {
                    _rtnStr += Environment.NewLine + "跟進組別/人員 : ";

                    foreach (var _af in wSMSAgentFollowList) {
                        if (_af.wIsMainInCharge == 'Y') {
                            _rtnStr += Environment.NewLine + string.Format("{0} - {1} - {2}{3}",
                                _af.wDeptCName,
                                _af.wTeamName,
                                _af.wCName,
                                (_af.wIsMainInCharge == 'Y' ? " (主)" : ""));
                        }
                    }

                    _rtnStr += " \r\n";
                }

                return _rtnStr;
            }

            set { __wSMSAgentFollowStr = value; }
        }

        public decimal? wRatio { get; set; }

        private string __wRatioStr = "";

        public string wRatioStr {
            get {
                if (wRatio == null) {
                    return "";
                } else {
                    return "- " + Convert.ToInt32(wRatio.Value).ToString() + "%";
                }
            }
            set { __wRatioStr = value; }
        }

        public string wFlowCd { get; set; }
        public string wCFLabel { get; set; }//OP#45202[SMS]合資label

        #region V2
        public string wIsIOUV2 { get; set; }
        public decimal wOutstanding_CAP { get; set; }
        public decimal wOutstanding_IO { get; set; }
        public decimal wOutstanding_CH { get; set; }
        public decimal wOutstanding_F_loan { get; set; }
        public decimal wOutstanding_F_NSettle { get; set; }
        public decimal wOutstanding_Y_loan { get; set; }
        public decimal wOutstanding_Y_NSettle { get; set; }
        public decimal wTTLIOUFreezeAmt { get; set; }
        public decimal wTTLOutstanding_CAP { get; set; }
        public decimal wTTLOutstanding_IO { get; set; }
        public decimal wTTLOutstanding_CH { get; set; }
        public decimal wTTLOutstanding_F_loan { get; set; }
        public decimal wTTLOutstanding_F_NSettle { get; set; }
        public decimal wTTLOutstanding_Y_loan { get; set; }
        public decimal wTTLOutstanding_Y_NSettle { get; set; }

        public string wCreditLabelStr { get; set; }
        public string wAgentRelateStr { get; set; }
        #endregion V2
    }
}