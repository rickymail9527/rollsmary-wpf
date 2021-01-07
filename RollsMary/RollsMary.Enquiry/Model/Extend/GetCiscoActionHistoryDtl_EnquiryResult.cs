using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using System;
using System.Linq;

namespace RollsMary.Enquiry.EnquiryService {
    public partial class GetCiscoActionHistoryDtl_EnquiryResult {
        public string wDTMFInput_ByRole {
            get {
                if (new string[] { "Administrator", "IT NETWORK TEAM" }.Contains(LoginInfo.wRoleCd)) {
                    return wDTMFInput;
                }
                return "";
            }
        }
    }
}
