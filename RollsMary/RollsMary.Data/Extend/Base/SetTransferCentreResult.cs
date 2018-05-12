using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {

    public partial class SetTransferCentreResult {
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