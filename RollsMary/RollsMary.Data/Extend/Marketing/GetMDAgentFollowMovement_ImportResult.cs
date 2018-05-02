using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MarketingContext {
    public partial class GetMDAgentFollowMovement_ImportResult {

        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}
