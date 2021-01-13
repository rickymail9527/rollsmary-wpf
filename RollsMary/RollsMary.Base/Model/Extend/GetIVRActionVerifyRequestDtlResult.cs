using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Linq;

namespace RollsMary.Base.IVRService {
    public partial class GetIVRActionVerifyRequestDtlResult {
        public void RaiseActionStr() {
            RaisePropertyChanged("wActionStr");
        }
        public string wActionStr {
            get {
                string _rtn = string.Empty;

                _rtn = Lang.txtCRMRouteFrom1 + wFrAgentCode_Display + " " + wFrAgentCName + Share.Global.OptionLst.IVRActionTypeOptLst.Options.Where(s => s.Key == wActionType).Select(s => s.Title).FirstOrDefault() +
                    string.Format(ConstantString.STR_AMT_FORMAT_SMS, Func.GetValueByBase(wAmount)) + Lang.global_txt10k + SysInfo.CurrencyList.Where(s => s.wCurrCode == wCurrCode).Select(s => s.wCName).FirstOrDefault();

                if (wActionType == "TRANSFER") {
                    _rtn = _rtn + Lang.txtTo + wToAgentCode_Display + " " + wToAgentCName;
                } else if (wActionType == "MARKER_ROLL" || wActionType == "CHIPB_ROLL") {
                    _rtn = _rtn + "," + Lang.txtActionRatio + string.Format(ConstantString.STR_AMT_FORMAT_SMS, wRatio) + Lang.txtPercentageSign;

                    //if (wIsTeleBet == "Y") {
                    //    _rtn = _rtn + "," + Lang.txtIsTelebetOrEasyBet;
                    //}

                    if (wActionType == "MARKER_ROLL") {
                        if (!string.IsNullOrEmpty(wSourceCurrCode)) {
                            _rtn = _rtn + "," + Lang.txtCompRateCurrCode + wSourceCurrCode;
                        }

                        if (wSourceAmount > 0) {
                            _rtn = _rtn + "," + Lang.txtFreezeAmount + string.Format(ConstantString.STR_AMT_FORMAT_SMS, Func.GetValueByBase(wSourceAmount)) + Lang.global_txt10k;
                        }
                    }
                }
                return _rtn;
            }
            set { }
        }
    }
}
