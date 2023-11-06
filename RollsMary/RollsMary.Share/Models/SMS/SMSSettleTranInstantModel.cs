using System;
using System.Collections.Generic;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class SMSSettleTranInstantModel {
        public long RowID { get; set; }

        public int wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public string wCageCName { get; set; }

        public string wCageEName { get; set; }

        public string wSettleTranNo { get; set; }

        public string wYearMth { get; set; }

        public System.Nullable<System.DateTime> wDate { get; set; }

        public DateTime wCurDateTime { get; set; }

        public System.Nullable<char> wShift { get; set; }

        public string wSettleType { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }

        public System.Nullable<decimal> wFxRate { get; set; }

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

        public System.Nullable<decimal> wCommission { get; set; }

        public System.Nullable<decimal> wCommissionCutoff { get; set; }

        public string wSettleCurrCodeDisplay { get; private set; }

        public string _wSettleCurrCode { get; set; }
        public string wSettleCurrCode { get { return _wSettleCurrCode; } set { _wSettleCurrCode = value; wSettleCurrCodeDisplay = _wSettleCurrCode?.ToSMSLvl3Tag(); } }


        public System.Nullable<decimal> wSettleFxRate { get; set; }

        public System.Nullable<decimal> wSettleCommissionCutoff { get; set; }

        public System.Nullable<char> wPaidAtMacau { get; set; }

        public string wStatus { get; set; }

        public System.Nullable<int> wPaidCompNo { get; set; }

        public System.Nullable<System.DateTime> wPaidDate { get; set; }

        public string wPaidShift { get; set; }

        public System.Nullable<long> wPaidBy { get; set; }

        public System.Nullable<System.DateTime> wPaidDt { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public DateTime wUpdDt { get; set; }

        public string wSettleLineGrp { get; set; }

        public string wPaidByCName { get; set; }

        public string wPaidByUsrId { get; set; }

        public string wPaidCompCName { get; set; }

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

        private string __wAgentNickName;
        public string wAgentNickName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentNickName);
            }
            set {
                __wAgentNickName = value;
            }
        }



        public string wLineGrp { get; set; }

        public string wViewGrp { get; set; }

        public System.Nullable<decimal> wIOUAmt { get; set; }

        public string wAgentCode_Display { get; set; }

        public System.Nullable<int> wVoidCompNo { get; set; }

        public string wVoidCompCName { get; set; }

        public System.Nullable<System.DateTime> wVoidDate { get; set; }

        public System.Nullable<System.DateTime> wVoidDateTime { get; set; }

        public string wVoidShift { get; set; }

        public System.Nullable<long> wVoidUpdBy { get; set; }

        public string wVoidByCName { get; set; }

        public DateTime wVoidUpdDt { get; set; }

        public string wType { get; set; }

        public string wRefSettleTranNo { get; set; }

        public string wToAgentCodeIn { get; set; }

        public string wToAgentCode { get; set; }



        private string __wToAgentCName;
        public string wToAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wToAgentCName);
            }
            set {
                __wToAgentCName = value;
            }
        }

        public string wToAgentCode_Display { get; set; }

        public int wIsRunMonthEnd { get; set; }

        public string wLastCompShiftYearMth { get; set; }

        public string wCompLocationGrp { get; set; }

        public System.Nullable<long> wCustomerRid { get; set; }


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


        private string __wAgentEName;

        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }


        private string __wToAgentEName;

        public string wToAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wToAgentEName);
            }
            set {
                __wToAgentEName = value;
            }
        }

        public string wLocationName { get; set; }

        public string wLocationEName { get; set; }

        public string wPaidByEName { get; set; }

        public string wPaidCompEName { get; set; }

        public string wRemarkCancel { get; set; }

        public System.Nullable<decimal> wCommissionCutoffHKD { get; set; }

        public string wEliteMember { get; set; }

        public string wEliteMemberName { get; set; }

        public string wCommissionLst { get; set; }

        public System.Nullable<long> wAuthBy { get; set; }

        public string wAuthByCName { get; set; }

        public string wAuthByUsrId { get; set; }

        public string wCommStr {
            get {
                string _wCommStr = "";
                List<MultiCurrAmtModel> _multiAmountLst = new List<MultiCurrAmtModel>();
                string[] _multiCurrAmt = wCommissionLst.Split("/".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                for (int p = 0; p < _multiCurrAmt.Length; p++) {
                    MultiCurrAmtModel _multiAmount = new MultiCurrAmtModel();
                    string[] _multiCurrAmtLst = _multiCurrAmt[p].Split(" ".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                    _multiAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[0]);
                    _multiAmount.wCurrCode = _multiCurrAmtLst[1];
                    _multiAmountLst.Add(_multiAmount);
                }

                //List<MultiCurrAmtModel> _multiAmountList = new List<MultiCurrAmtModel>();

                //(from u in _multiAmountLst orderby u.wCurrCode == wCurrCode ? 1 : 2 select u).Cast<MultiCurrAmtModel>().ToList();

                string _msgttl = "";
                //foreach (var _multiAmt in _multiAmountList) {
                foreach (var _multiAmt in _multiAmountLst) {
                    //if (_msgttl != "")

                    _msgttl += string.Format("{0} {1}", Func.FormatAmtWithBillionString(Func.GetValueByBase(_multiAmt.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y'), _multiAmt.wCurrCodeDisplay);
                    //_msgttl += "<" + _multiAmt.wCurrCode + "_S>";
                    //Luis format
                }
                _wCommStr = _msgttl;
                return _wCommStr;
            }
        }

        public string wPhraseCommissionHKD {
            get {
                string _wPhraseCommissionHKD = "";
                //_wPhraseCommissionHKD = " (" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wCommissionCutoff), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + "<wtxt"+wCurrCode+">" + ")";
                //Luis format
                _wPhraseCommissionHKD = Func.FormatAmtWithBillionString(Func.GetValueByBase(wCommissionCutoff), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + wCurrCodeDisplay;

                return _wPhraseCommissionHKD;
            }
        }

        public string wWrittenLang { get; set; }

        public string wStoreCashStr { get; set; }

        public string wToStoreCashStr { get; set; }

        public string wRollingStr { get; set; }

        public string wIsInstantTo { get; set; }
        public string wIsCashCust { get; set; }

        public List<SMSAgentFollowModel> wSMSAgentFollowList { get; set; }

        public string wSMSAgentFollowStr {
            get {
                string _rtnStr = "";

                if (wSMSAgentFollowList?.Count > 0) {
                    _rtnStr += Environment.NewLine + "跟進組別/人員 : ";

                    foreach (var _af in wSMSAgentFollowList) {
                        if (_af.wIsMainInCharge == 'Y') {
                            _rtnStr += Environment.NewLine + string.Format("{0} - {1} - {2}{3}{4}",
                                "[" + _af.wDeptCName,
                                _af.wTeamName,
                                _af.wCName,
                                (_af.wIsMainInCharge == 'Y' ? " (主)" : ""),
                                "](user://" + _af.wUsrId + ")"
                                );
                        }
                    }

                    _rtnStr += " \r\n";
                }

                return _rtnStr;
            }

            set { wSMSAgentFollowStr = value; }
        }
        public string wCFLabel { get; set; }//OP#45202[SMS]合資label
    }
}