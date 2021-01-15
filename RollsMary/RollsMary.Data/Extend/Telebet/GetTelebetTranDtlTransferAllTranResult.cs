using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SUNERP.TelebetContext {
    public partial class GetTelebetTranDtlTransferAllTranResult {
        private string _TransferName;

        [DataMember]
        public string TransferName {
            get {
                return AcsUtils.GetTranferName(TransferType, RecType);
            }
            set { _TransferName = value; }
        }
    }
}
