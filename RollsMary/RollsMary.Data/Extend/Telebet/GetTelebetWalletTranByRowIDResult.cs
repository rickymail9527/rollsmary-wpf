using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SUNERP.TelebetContext {
    public partial class GetTelebetWalletTranByRowIDResult {
        [DataMember]
        public string RecordState { get; set; }
        public decimal AmountCash { get; set; }
        public decimal AmountMarker { get; set; }
        public decimal AmountWin { get; set; }
    }
}
