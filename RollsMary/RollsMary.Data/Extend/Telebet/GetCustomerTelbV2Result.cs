using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.TelebetContext {
    public partial class GetCustomerTelbV2Result {

        [DataMember]
        public string wIsOutSiteVis {
            get {
                if ((wSysStage == '2' || wSysStage == '3') || wStatus == 'O') {
                    return "Y";
                }

                return "N";

            }
            set { }
        }

    }
}
