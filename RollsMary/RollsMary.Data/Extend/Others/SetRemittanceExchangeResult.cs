using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OthersContext {

    public partial class SetRemittanceExchangeResult {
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