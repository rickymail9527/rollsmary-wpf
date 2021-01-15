using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetPokerTranAgentCapitalLstResult {

        [DataMember]
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}
