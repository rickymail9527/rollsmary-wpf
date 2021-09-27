using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SUNERP.TelebetContext {
    public partial class GetTelebetTranDtlLst_ByAdmissionIDResult {
        [DataMember]
        public string VisRetryFundOutProcess {
            get {
                if (ActionType == "FUND_OUT_REQUEST" && SysStatus == 'F') {
                    return "Y";
                }

                return "N";

            }
            set { }
        }
    }
}
