using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class SetRollingCentrePokerResult {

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