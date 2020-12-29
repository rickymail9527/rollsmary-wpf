using System.Runtime.Serialization;

namespace RollsMary.Settlement.SettlementService {
    public partial class GetSettleInstantCommSetLstResult {

        [OnDeserialized()]
        public void Init(StreamingContext context) {
            wIsModify = false;
        }

        public bool wIsModify { get; set; }

        //深克隆
        public object Clone() {
            return base.MemberwiseClone();
        }
    }
}
