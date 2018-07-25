using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Linq;

namespace RollsMary.Enquiry.EnquiryService {
    public partial class GetIVRActionVerifyRequestDtl_EnquiryResult {
        private string __wActionDesc;
        public string wActionDesc {
            get {
                string _rtn = string.Empty;

                _rtn = Lang.txtCRMRouteFrom1 + wFromAgentCode_Display + Share.Global.OptionLst.IVRActionTypeOptLst.Options.Where(s => s.Key == wActionType).Select(s => s.Title).FirstOrDefault() +
                    string.Format(ConstantString.STR_AMT_FORMAT_SMS, Func.GetValueByBase(wAmount)) + Lang.global_txt10k + SysInfo.CurrencyList.Where(s => s.wCurrCode == wCurrCode).Select(s => s.wCName).FirstOrDefault();

                if (wActionType == "TRANSFER") {
                    _rtn = _rtn + Lang.txtTo + wToAgentCode_Display;
                } else if (wActionType == "MARKER_ROLL" || wActionType == "CHIPB_ROLL") {
                    _rtn = _rtn + Lang.txtActionRatio + string.Format(ConstantString.STR_AMT_FORMAT_SMS, wRatio);
                }
                return _rtn;
            }
        }
    }
}
