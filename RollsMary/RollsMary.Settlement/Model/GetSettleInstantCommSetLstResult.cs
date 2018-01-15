using System.Runtime.Serialization;

namespace RollsMary.Settlement.Service {
    public partial class GetSettleInstantCommSetLstResult {

        [OnDeserialized()]
        public void Init(StreamingContext context) {
            wIsModify = false;
        }

        public bool wIsModify { get; set; }
    }
}
