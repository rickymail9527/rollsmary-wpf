using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.TelebetContext {
    public partial class SetTelebetExchangeResult {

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
