using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Models.SMS {

    public class SMSCapitalTranModel {
        public System.Nullable<long> RowID { get; set; }

        public System.Nullable<int> wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public System.Nullable<System.DateTime> wDate { get; set; }

        public DateTime wCurDateTime { get; set; }

        public System.Nullable<char> wShift { get; set; }

        public System.Nullable<System.DateTime> wOrgDate { get; set; }

        public string wTranType { get; set; }

        public string wAgentCodeIn { get; set; }

        //private string __wDepositor;
        //public string wDepositor {
        //    get {
        //        return Utils.GetSMSMaskClientName(__wDepositor);
        //    }
        //    set {
        //        __wDepositor = value;
        //    }
        //}
        public string wDepositor { get; set; }

        public string wRefNo { get; set; }

        public string wChipCode { get; set; }

        public System.Nullable<decimal> wAmount { get; set; }

        public System.Nullable<decimal> wAmountToNew { get; set; }

        public System.Nullable<decimal> wTotSetAmt { get; set; }

        public System.Nullable<char> wType { get; set; }

        public string wRemark { get; set; }

        public System.Nullable<char> wStatus { get; set; }

        public System.Nullable<System.DateTime> wLastSettleDate { get; set; }

        public string wPeriodCodeIn { get; set; }

        public System.Nullable<int> wPrtPage { get; set; }

        public System.Nullable<int> wPrtRow { get; set; }

        public string wLinkRefNo { get; set; }

        public string wGuid { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public string wCageCName { get; set; }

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

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }


        public System.Nullable<decimal> wMthInterestAmt { get; set; }

        public System.Nullable<decimal> wMthInterestAmtGroup { get; set; }

        public System.Nullable<decimal> wCapitalAmt { get; set; }

        public System.Nullable<decimal> wCapitalAmtGroup { get; set; }

        public System.Nullable<decimal> wFreezeAmt { get; set; }

        public System.Nullable<decimal> wFreezeAmtGroup { get; set; }

        public System.Nullable<decimal> wYellowAmt { get; set; }

        public System.Nullable<decimal> wYellowAmtGroup { get; set; }

        public System.Nullable<decimal> wGroupMarkerAmt { get; set; }

        public System.Nullable<decimal> wGroupMarkerAmtGroup { get; set; }

        public System.Nullable<decimal> wGrpTotAmt { get; set; }

        public string wUsrId { get; set; }

        public string wUpdByCName { get; set; }

        public string wAuthByUsrId { get; set; }

        public string wAuthByCName { get; set; }

        public string wAgentLine { get; set; }

        public string wMthInterestAmtStr { get; set; }

        public string wCapitalAmtStr { get; set; }

        public string wForeignCapitalAmtStr { get; set; }

        public string wFreezeAmtStr { get; set; }

        public string wHoldChipAmtStr { get; set; }

        public string wOperateAmtStr { get; set; }

        public string wGroupMarkerAmtStr { get; set; }

        public System.Nullable<decimal> wMthInterestAmtHKD { get; set; }

        public System.Nullable<decimal> wCapitalAmtHKD { get; set; }

        public System.Nullable<decimal> wForeignCapitalAmtHKD { get; set; }

        public System.Nullable<decimal> wFreezeAmtHKD { get; set; }

        public System.Nullable<decimal> wOperateAmtHKD { get; set; }

        public System.Nullable<decimal> wHoldChipAmtHKD { get; set; }

        public System.Nullable<decimal> wGroupMarkerAmtHKD { get; set; }

        public string wBPlayRefNo { get; set; }

        public System.Nullable<char> wBPlayIsSecretPlay { get; set; }

        public string wBPlayAgentPortionStr { get; set; }

        private string __wAgentName = string.Empty;

        public string wAgentName {
            get {
                return ((wWrittenLang == "HKG" || wAgentEName == string.Empty) ? wAgentCName : wAgentEName);
            }
            set { __wAgentName = value; }
        }

        private string _wTranTypeStr = string.Empty;

        public string wTranTypeStr { get; set; }

        private string _wAmountStr = string.Empty;

        public string wAmountStr {
            get {
                string _rtn = string.Empty;
                _rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set {
                _wAmountStr = value;
            }
        }

        private string _wCurrCodeStr = string.Empty;
        public string wCurrCodeStr { get; set; }

        private string _wBalanceStr = string.Empty;

        public string wBalanceStr {
            get {
                string _rtn = string.Empty;
                _rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(wGrpTotAmt), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set {
                _wBalanceStr = value;
            }
        }

        private string _wGrpAmtStr = string.Empty;

        public string wGrpAmtStr {
            get {
                string _rtn = string.Empty;
                switch (wType) {
                    case 'M':
                        _rtn = wMthInterestAmtStr;
                        break;

                    case 'F':
                        _rtn = wFreezeAmtStr;
                        break;

                    case 'S':
                        _rtn = wCapitalAmtStr;
                        break;

                    case 'C':
                        _rtn = wForeignCapitalAmtStr;
                        break;

                    case 'H':
                        _rtn = wHoldChipAmtStr;
                        break;

                    case 'O':
                        _rtn = wOperateAmtStr;
                        break;
                    case 'G':
                        _rtn = wGroupMarkerAmtStr;
                        break;
                }
                return _rtn;
            }
            set { _wGrpAmtStr = value; }
        }

        private decimal _wGrpAmtHKD = decimal.Zero;

        public decimal wGrpAmtHKD {
            get {
                decimal _rtn = decimal.Zero;
                switch (wType) {
                    case 'M':
                        _rtn = (decimal)wMthInterestAmtHKD;
                        break;

                    case 'F':
                        _rtn = (decimal)wFreezeAmtHKD;
                        break;

                    case 'S':
                        _rtn = (decimal)wCapitalAmtHKD;
                        break;

                    case 'C':
                        _rtn = (decimal)wForeignCapitalAmtHKD;
                        break;

                    case 'H':
                        _rtn = (decimal)wHoldChipAmtHKD;
                        break;

                    case 'O':
                        _rtn = (decimal)wOperateAmtHKD;
                        break;
                    case 'G':
                        _rtn = (decimal)wGroupMarkerAmtHKD;
                        break;
                }
                return _rtn;
            }
            set { _wGrpAmtHKD = value; }
        }

        private string _wtagGrpTtlDtl;

        public string wtagGrpTtlDtl {
            get {
                string _rtn = string.Empty;
                List<Share.Models.MultiCurrAmtModel> _multiStoreAmountLst = new List<Share.Models.MultiCurrAmtModel>();

                string[] _multiCurrAmt = wGrpAmtStr.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                for (int i = 0; i < _multiCurrAmt.Length; i++) {
                    MultiCurrAmtModel _multiStoretotalAmount = new MultiCurrAmtModel();
                    string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                    _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                    _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                    if (_multiStoretotalAmount.wAmount != 0) {
                        _multiStoreAmountLst.Add(_multiStoretotalAmount);
                    }
                }
                if (_multiStoreAmountLst.Any()) {
                    foreach (var _multiStoretotalAmt in _multiStoreAmountLst) {
                        _rtn += (string.IsNullOrEmpty(_rtn) ? string.Empty : "\r\n") + _multiStoretotalAmt.wCurrCodeDisplay + "：" + Func.FormatAmtWithBillionString(Func.GetValueByBase(_multiStoretotalAmt.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                    }
                } else {

                    //OP#530 凍碼結餘 無資料時要顯示 0 萬
                    _rtn = "0 <wtxtTenK>";
                }

               
                
                return _rtn;
            }
            set { _wtagGrpTtlDtl = value; }
        }

        private string _wGrpTtlAmtHKDStr;

        public string wGrpTtlAmtHKDStr {
            get {
                string _rtn = string.Empty;
                _rtn = Func.FormatAmtWithBillionString(Func.GetValueByBase(wGrpAmtHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                return _rtn;
            }
            set {
                _wGrpTtlAmtHKDStr = value;
            }
        }

        public string wWrittenLang { get; set; }

        public string wCFLabel { get; set; }
    }
}
