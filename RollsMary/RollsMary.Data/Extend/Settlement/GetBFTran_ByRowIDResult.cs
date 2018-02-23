using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {
    public partial class GetBFTran_ByRowIDResult {
        [DataMember]
        public string wYear { get; set; }
        [DataMember]
        public string wMonth { get; set; }
    }
}
