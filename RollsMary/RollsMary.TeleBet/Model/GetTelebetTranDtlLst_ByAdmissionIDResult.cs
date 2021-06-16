using System.Linq;

namespace RollsMary.TeleBet.TelebetService {
    public partial class GetTelebetTranDtlLst_ByAdmissionIDResult {
        public bool IsShowDetail {
            get {
                string[] ShowActionTypeLst = { "FUND_IN", "FUND_IN_REQUEST", "FUND_OUT_SUCCESS", "TRANSFER_FUND_IN", "TRANSFER_FUND_OUT",
                                               "EXCHANGE","ROLLBACK_EXCHANGE"};
                if (ShowActionTypeLst.Contains(ActionType)) {
                    return true;
                } else {
                    return false;
                }
            }
        }
    }
}
