
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SUNERP.TelebetContext {
    public partial class GetTelebetTranFundInRequestByRowIDResult {

        [DataMember]
        public bool IsEnableRatio {
            get {
                if (CurrentActiveRatio == null) {
                    return true;
                } else {
                    return false;
                }
            }
            set { }
        }


    }
}
