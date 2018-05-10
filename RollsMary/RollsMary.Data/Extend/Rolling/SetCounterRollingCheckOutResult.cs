using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class SetCounterRollingCheckOutResult {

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