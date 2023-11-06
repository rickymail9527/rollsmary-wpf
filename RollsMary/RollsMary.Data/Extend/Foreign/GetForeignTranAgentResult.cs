using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ForeignDataContext {

    public partial class GetForeignTranAgentResult {
        private string _RecordState = "N";
        private bool _CanDel = true;

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        [DataMember]
        public bool CanDel {
            get { return _CanDel; }
            set { _CanDel = value; }
        }
    }
}