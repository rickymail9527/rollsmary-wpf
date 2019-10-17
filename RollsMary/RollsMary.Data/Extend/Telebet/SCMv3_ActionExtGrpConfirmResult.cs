using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.TelebetContext {
    public partial class SCMv3_ActionExtGrpConfirmResult {

        private string _wTransferName;

        [DataMember]
        public string wTransferName {
            get {
                return AcsUtils.GetTranferName(wTransferType, wType);
            }
            set { _wTransferName = value; }
        }

    }
}
