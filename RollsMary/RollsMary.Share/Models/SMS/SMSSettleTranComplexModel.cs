using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SMSSettleTranComplexModel {
        public long RowID { get; set; }

        public int wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public string wCageCName { get; set; }

        public string wCageEName { get; set; }

        public string wSettleTranNo { get; set; }

        public string wYearMth { get; set; }

        public System.Nullable<System.DateTime> wDate { get; set; }

        public System.DateTime wCurDateTime { get; set; }

        public System.Nullable<char> wShift { get; set; }

        public string wSettleType { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }


        public System.Nullable<decimal> wC_Roll { get; set; }

        public System.Nullable<decimal> wC_Comm { get; set; }

        public System.Nullable<decimal> wC_Drink { get; set; }

        public System.Nullable<decimal> wS_Roll { get; set; }

        public System.Nullable<decimal> wS_Comm { get; set; }

        public System.Nullable<decimal> wS_Drink { get; set; }

        public System.Nullable<decimal> wI_Roll { get; set; }

        public System.Nullable<decimal> wI_Comm { get; set; }

        public System.Nullable<decimal> wI_Drink { get; set; }

        public System.Nullable<decimal> wCI_Roll { get; set; }

        public System.Nullable<decimal> wCI_Comm { get; set; }

        public System.Nullable<decimal> wCI_Drink { get; set; }

        public System.Nullable<decimal> wBFDrink { get; set; }

        public System.Nullable<decimal> wBFDrinkDeduct { get; set; }

        public System.Nullable<decimal> wBFExp { get; set; }

        public System.Nullable<decimal> wBFExpDeduct { get; set; }

        public System.Nullable<decimal> wPenalty { get; set; }

        public System.Nullable<decimal> wPenaltyDeduct { get; set; }

        public System.Nullable<decimal> wCurTotComm { get; set; }

        public System.Nullable<decimal> wCurTotDrink { get; set; }

        public System.Nullable<decimal> wCurTotExp { get; set; }

        public System.Nullable<decimal> wCurTotExp_Card { get; set; }

        public System.Nullable<decimal> wDrinkToNextMonth { get; set; }

        public System.Nullable<decimal> wDrinkToCash { get; set; }

        public System.Nullable<decimal> wDrinkRemain { get; set; }

        public System.Nullable<decimal> wExpRemain { get; set; }

        public System.Nullable<decimal> wExpRemainFinal_Normal { get; set; }

        public System.Nullable<decimal> wExpRemainFinal_Card { get; set; }

        public System.Nullable<decimal> wCommission { get; set; }

        public System.Nullable<decimal> wCommissionCutoff { get; set; }

        public char wStatus { get; set; }

        public System.Nullable<int> wPaidCompNo { get; set; }

        public System.Nullable<System.DateTime> wPaidDate { get; set; }

        public string wPaidShift { get; set; }

        public System.Nullable<long> wPaidBy { get; set; }

        public System.Nullable<System.DateTime> wPaidDt { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public DateTime wUpdDt { get; set; }

        public string wSettleLineGrp { get; set; }

        public System.Nullable<decimal> wCurTotDrinkRemain { get; set; }

        public string wPaidByCName { get; set; }

        public string wPaidByEName { get; set; }

        public string wPaidByUsrId { get; set; }

        public string wPaidCompCName { get; set; }

        public string wPaidCompEName { get; set; }

        public string wAgentCode { get; set; }


        private string __wAgentCName;

        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }


        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }

        public string wLineGrp { get; set; }

        public string wViewGrp { get; set; }

        public System.Nullable<decimal> wIOUAmt { get; set; }

        public string wAgentCode_Display { get; set; }


        private string __wRecByCName;
        public string wRecByCName {
            get {
                return Utils.GetSMSMaskClientName(__wRecByCName);
            }
            set {
                __wRecByCName = value;
            }
        }

        public string wRemark { get; set; }

        public string wRemarkCancel { get; set; }

        public System.Nullable<decimal> wDrinkToCashRate { get; set; }

        public System.Nullable<decimal> wCurTotExp_Org { get; set; }

        public System.Nullable<decimal> wCurTotExp_CardOrg { get; set; }

        public System.Nullable<decimal> wCurTotExpFxRate { get; set; }

        public System.Nullable<decimal> wGlobalPoint_InHKD { get; set; }

        public System.Nullable<decimal> wGlobalPointUse_InHKD { get; set; }

        public System.Nullable<decimal> wGlobalPointUse_InForeignCurr { get; set; }

        public System.Nullable<decimal> wGlobalPointFxRateToLocal { get; set; }

        public System.Nullable<decimal> wCommissionCutoffHKD { get; set; }

        public System.Nullable<decimal> wRealCommissionCutoffHKD { get; set; }

        public string wLocationGrp { get; set; }

        public string wLocationName { get; set; }

        public string wLocationEName { get; set; }

        public System.Nullable<long> wCentralUpdBy { get; set; }

        public string wCentralUpdbyCName { get; set; }

        public System.Nullable<long> wAuthBy { get; set; }

        public string wAuthByCName { get; set; }

        public string wAuthByUsrId { get; set; }

        public string wIVRAuthBy { get; set; }

        public string wIVRAuthByCName { get; set; }

        public System.Nullable<System.DateTime> wIVRAuthDt { get; set; }

        public System.Nullable<long> wCustomerRid { get; set; }

        public System.Nullable<decimal> wBFExpAmt { get; set; }

        public System.Nullable<bool> wIsTryRun { get; set; }

        public System.Nullable<int> wCnt { get; set; }

        public string wCommStr { get; set; }

        public string wGrpCommTtlDtl {
            get {
                string _wGrpCommTtlDtl = "";
                if (wCommStr != "") {
                    //Multi Store Ttl
                    List<MultiCurrAmtModel> _multiStoreAmountLst = new List<MultiCurrAmtModel>();

                    string[] _multiCurrAmt = wCommStr.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                    for (int i = 0; i < _multiCurrAmt.Length; i++) {
                        MultiCurrAmtModel _multiStoretotalAmount = new MultiCurrAmtModel();
                        string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                        _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                        _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                        _multiStoretotalAmount.wLocationCName = _multiCurrAmtLst[2];
                        _multiStoretotalAmount.wLocationEName = _multiCurrAmtLst[3];
                        if (_multiStoretotalAmount.wAmount != 0) {
                            _multiStoreAmountLst.Add(_multiStoretotalAmount);
                        }
                    }
                    if (_multiStoreAmountLst.Count > 0) {
                        //_t.wMessage = _t.wMessage.Replace("<tagGrpCommTtlDtl>",getMessageByItemCode("tagGrpCommTtlDtl", _t.wWrittenLang));
                        string _msgStoretttl = "";
                        //string _location = "";
                        //string _locationStr = "";
                        foreach (var _multiStoretotalAmt in _multiStoreAmountLst) {
                            //if (_location != _multiStoretotalAmt.wLocationCName) {
                            //    _location = _multiStoretotalAmt.wLocationCName;
                            //    _locationStr = Environment.NewLine + "<wtxtLocationGrp>" + ((wWrittenLang == "HKG" || wWrittenLang == "CHN") ? _multiStoretotalAmt.wLocationCName : _multiStoretotalAmt.wLocationEName);
                            //} else {
                            //    _locationStr = "";
                            //}

                            //_msgStoretttl += _locationStr + Environment.NewLine;
                            _msgStoretttl += Func.FormatAmtWithBillionString(Func.GetValueByBase(_multiStoretotalAmt.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                            _msgStoretttl += " " + _multiStoretotalAmt.wCurrCodeDisplay;
                        }
                        _wGrpCommTtlDtl += _msgStoretttl;
                    }
                }

                return _wGrpCommTtlDtl;
            }
        }

        public string wChipBalanceStr { get; set; }

        public string wGrpTtl {
            get {
                string _wGrpTtl = "";
                if (wChipBalanceStr != "") {
                    List<MultiCurrAmtModel> _multiStoreAmountLst = new List<MultiCurrAmtModel>();

                    string[] _multiCurrAmt = wChipBalanceStr.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                    for (int i = 0; i < _multiCurrAmt.Length; i++) {
                        MultiCurrAmtModel _multiStoretotalAmount = new MultiCurrAmtModel();
                        string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                        _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                        _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                        //if (_multiStoretotalAmount.wAmount != 0) {
                        _multiStoreAmountLst.Add(_multiStoretotalAmount);
                        //}
                    }
                    if (_multiStoreAmountLst.Count > 0) {

                        string _msgStoretttl = "";
                        foreach (var _multiStoretotalAmt in _multiStoreAmountLst) {
                            _msgStoretttl += Environment.NewLine;
                            _msgStoretttl += _multiStoretotalAmt.wCurrCodeDisplay + "：";
                            _msgStoretttl += Func.FormatAmtWithBillionString(Func.GetValueByBase(_multiStoretotalAmt.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                        }
                        _wGrpTtl += _msgStoretttl;
                    }
                }

                return _wGrpTtl;
            }
        }

        public string wWrittenLang { get; set; }

        public string wGrpCommRewardsTtlDtl {
            get {
                string _wGrpCommTtlDtl = "";
                if (wCommStr != "") {
                    //Multi Store Ttl
                    List<MultiCurrAmtModel> _multiStoreAmountLst = new List<MultiCurrAmtModel>();

                    string[] _multiCurrAmt = wCommStr.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                    for (int i = 0; i < _multiCurrAmt.Length; i++) {
                        MultiCurrAmtModel _multiStoretotalAmount = new MultiCurrAmtModel();
                        string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                        _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                        _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                        _multiStoretotalAmount.wLocationCName = _multiCurrAmtLst[2];
                        _multiStoretotalAmount.wLocationEName = _multiCurrAmtLst[3];
                        if (_multiStoretotalAmount.wAmount != 0) {
                            _multiStoreAmountLst.Add(_multiStoretotalAmount);
                        }
                    }
                    if (_multiStoreAmountLst.Count > 0) {
                        //_t.wMessage = _t.wMessage.Replace("<tagGrpCommTtlDtl>",getMessageByItemCode("tagGrpCommTtlDtl", _t.wWrittenLang));
                        string _msgStoretttl = "";
                        int count = 0;
                        foreach (var _multiStoretotalAmt in _multiStoreAmountLst) {
                            if (count > 0)
                                _msgStoretttl += Environment.NewLine;

                            _msgStoretttl += Func.FormatAmtWithBillionString(Func.GetValueByBase(_multiStoretotalAmt.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                            _msgStoretttl += " " + _multiStoretotalAmt.wCurrCodeDisplay;
                            count++;
                        }
                        _wGrpCommTtlDtl += _msgStoretttl;
                    }
                }

                return _wGrpCommTtlDtl;
            }
        }
        public string wRewardsRemark {
            get {
                return wYearMth + "<wtxtRewardsRemark>";
            }
        }
        public string wCFLabel { get; set; }//OP#45202[SMS]合資label
    }
}