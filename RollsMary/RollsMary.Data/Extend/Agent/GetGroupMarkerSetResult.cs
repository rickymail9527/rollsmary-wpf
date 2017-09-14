using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetGroupMarkerSetResult {
        private string _RecordState = "N";
        private string _AgentCode;
        private string _LineGrp;

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        [DataMember]
        public string LineGrp {
            get { return _LineGrp; }
            set { _LineGrp = value; }
        }
    }
}
