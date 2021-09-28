using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.TelebetContext {
    public partial class GetTelebetTranDtlLst_TelebetResult {

        [DataMember]
        public string wVisRetryFundOutProcess {
            get {
                if (wType == "FUND_OUT_PROCESS" && wSysStatus == 'F') {
                    return "Y";
                }

                return "N";

            }
            set { }
        }

        [DataMember]
        public string wVisDetail {
            get {
                if (wType == "FUND_OUT_PROCESS" || wType == "EXCHANGE") {
                    return "Y";
                }

                return "N";

            }
            set { }
        }
    }
}
