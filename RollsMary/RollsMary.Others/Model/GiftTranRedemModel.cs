using RollsMary.Share.Models;

namespace RollsMary.Others.OthersService {
    public partial class GiftTranRedemModel : ModelBase {
        public string wAgentCodeIn { get; set; }
        public long? wEventRid { get; set; }
        public long? wEventDtlRid { get; set; }
    }
}
