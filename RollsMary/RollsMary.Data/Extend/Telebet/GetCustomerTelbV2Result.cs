using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.TelebetContext {
    public partial class GetCustomerTelbV2Result {

        [DataMember]
        public string wIsOutSiteVis {
            get {
                if ((wSysStage == "202" || wSysStage == "203") || wStatus == 'O') {
                    return "Y";
                }

                return "N";

            }
            set { }
        }

    }
}
