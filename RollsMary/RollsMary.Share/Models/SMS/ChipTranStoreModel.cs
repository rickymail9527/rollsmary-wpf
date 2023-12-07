using System;
using System.Collections.Generic;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class ChipTranStoreModel {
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

        public string wAuthByCName { get; set; }
        public string wAuthByUsrId { get; set; }

        public string wBPlayAgentPortionStr { get; set; }

        public char wBPlayIsSecretPlay { get; set; }

        public string wBPlayRefNo { get; set; }

        public string wCageCName { get; set; }

        public string wCageEName { get; set; }

        public string wCageCodeIn { get; set; }

        public decimal wCashChip { get; set; }

        public Nullable<decimal> wCashChip_ToNew { get; set; }

        public Nullable<decimal> wCashChipAmt { get; set; }

        public Nullable<decimal> wCashChipAmtGroup { get; set; }

        public string wChipCode { get; set; }

        public int wCompNo { get; set; }

        public string wCounter { get; set; }

        public DateTime wCurDateTime { get; set; }

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }

        public DateTime wDate { get; set; }

        public string wDepositor { get; set; }
        //private string __wDepositor = "";
        //public string wDepositor {
        //    get {
        //        return Utils.GetSMSMaskClientName(__wDepositor);
        //    }
        //    set {
        //        __wDepositor = value;
        //    }
        //}

        public Nullable<decimal> wGrpTotAmt_Cash { get; set; }

        public string wGuid { get; set; }

        public Nullable<DateTime> wLastSettleDate { get; set; }

        public string wLinkRefNo { get; set; }

        public decimal wMthInterestAmt { get; set; }

        public decimal wNNChip { get; set; }

        public Nullable<decimal> wNNChip_ToNew { get; set; }

        public Nullable<decimal> wNNChipAmt { get; set; }

        public Nullable<decimal> wNNChipAmtGroup { get; set; }

        public DateTime wOrgDate { get; set; }

        public string wPeriodCodeIn { get; set; }

        public Nullable<int> wPrtPage { get; set; }

        public Nullable<int> wPrtRow { get; set; }

        public string wRefNo { get; set; }

        public string wRemark { get; set; }

        public char wShift { get; set; }

        public char wStatus { get; set; }

        public decimal wStoreCashChipHKD { get; set; }

        public string wStoreCashStr { get; set; }
        public string wStoreCashStrLocal { get; set; }
        public string wStoreCashStrOverSea { get; set; }

        public string wStoreType { get; set; }

        public Nullable<decimal> wTotSetAmt_Cash { get; set; }

        public Nullable<decimal> wTotSetAmt_NN { get; set; }

        public string wTranType { get; set; }

        public char wType { get; set; }

        public Nullable<long> wUpdBy { get; set; }

        public string wUpdByCName { get; set; }

        public Nullable<DateTime> wUpdDt { get; set; }

        public string wUsrId { get; set; }

        public decimal wTtlCashChip {
            //get {
            //    return wCashChip - (wCashChip_ToNew ?? 0);
            //}
            get;
            set;
        }

        public decimal wChipTranCompanyTotalAmount { get; set; }
        public string wRemarkStr { get; set; }
        //public decimal wChipTranCompanyTotalAmount {
        //    get {
        //        return (wCashChipAmtGroup ?? 0) + (wNNChipAmtGroup ?? 0);
        //    }
        //}

        //public string wRemarkStr {
        //    get {
        //        if (wBPlayIsSecretPlay == "Y" || (wRemark ?? "") == "") {
        //            return "--";
        //        }
        //        else {
        //            return wRemark;
        //        }
        //    }
        //}
        public decimal wCapital { get; set; }

        public string wBPlayCurrCodeDisplay { get; private set; }

        public string _wBPlayCurrCode { get; set; }
        public string wBPlayCurrCode { get { return _wBPlayCurrCode; } set { _wBPlayCurrCode = value; wBPlayCurrCodeDisplay = _wBPlayCurrCode?.ToSMSLvl3Tag(); } }

        public decimal wWinLoss { get; set; }

        public string wWinLossStr {
            get {
                string _rtn = "";
                if (wWinLoss > 0)
                    _rtn = "<wtxtUp>";
                else if (wWinLoss == 0)
                    _rtn = "<wtxtLevel>";
                else
                    _rtn = "<wtxtDown>";

                return _rtn + Func.FormatAmtWithBillionString(Math.Abs(Func.GetValueByBase(wWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wWinLossStr = value; }
        }

        public decimal wSettleRealWinLoss { get; set; }

        public string wSettleCurrCodeDisplay { get; private set; }

        public string _wSettleCurrCode { get; set; }
        public string wSettleCurrCode { get { return _wSettleCurrCode; } set { _wSettleCurrCode = value; wSettleCurrCodeDisplay = _wSettleCurrCode?.ToSMSLvl3Tag(); } }


        public decimal wRolling { get; set; }

        public List<SMSCentreIOUAmountModel> wIOULst { get; set; }

        public string wIOUString {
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
                                _rtn += string.IsNullOrEmpty(_rtnIOU) ? "" : ("\r\n" + _PreReturnType);
                                _rtn += string.IsNullOrEmpty(_rtnIOU) ? "" : ("\r\n" + _rtnIOU);
                                _rtn += (string.IsNullOrEmpty(_rtnPenalty) ? "" : ((string.IsNullOrEmpty(_rtn) ? "" : "\r\n") + "<wtxtRtnPanaltyAmt>" + "\r\n" + _rtnPenalty));
                                _rtnIOU = "";
                                _rtnPenalty = "";
                                _PreReturnType = _strReturnType;
                            }
                            //<wtxtRtnPanaltyAmt>
                            if (result.wAmount > 0) {
                                //OP#530 B數結算(簽M) 修改前
                                // _rtnIOU += (_rtnIOUCount > 0 ? "\r\n" : "") + result.wCurrCodeDisplay + ":" + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(result.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y'));
                                //OP#530 B數結算(簽M) 移除幣別並不換行
                                _rtnIOU += (_rtnIOUCount > 0 ? "\r\n" : "") + "：" + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(result.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y'));

                                _rtnIOUCount++;
                            }
                            if (result.wPenaltyRtnAmount > 0) {
                                _rtnPenalty += (_rtnPenaltyCount > 0 ? "\r\n" : "") + (result.wCurrCodeDisplay + ":" + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(result.wPenaltyRtnAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')));
                                _rtnPenaltyCount++;
                            }
                        }
                        _rtn += string.IsNullOrEmpty(_rtnIOU) ? "" : ("\r\n" + _strReturnType);

                        //OP#530 B數結算(簽M) 修改前 
                        //_rtn += string.IsNullOrEmpty(_rtnIOU) ? "" : ("\r\n" + _rtnIOU);
                        //OP#530 B數結算(簽M) 移除幣別並不換行
                        _rtn += string.IsNullOrEmpty(_rtnIOU) ? "" : _rtnIOU;
                        _rtn += (string.IsNullOrEmpty(_rtnPenalty) ? "" : ((string.IsNullOrEmpty(_rtn) ? "" : "\r\n") + "<wtxtRtnPanaltyAmt>" + "\r\n" + _rtnPenalty));

                    }
                }

                return _rtn;
            }
            set { wIOUString = value; }
        }
        public string wWrittenLang { get; set; }

        public string wIsVoid { get; set; }

        public string wMthInterestAmtStr { get; set; }

        public decimal wHoldStoreAmt { get; set; }

        public decimal wCapitalTips { get; set; }
        public decimal wCustCommission { get; set; }

        public decimal? wRatio { get; set; }

        public decimal wCashAmount { get; set; }

        public string wCFLabel { get; set; }
    }
}
