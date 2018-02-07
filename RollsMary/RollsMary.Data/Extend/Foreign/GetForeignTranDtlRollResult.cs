using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ForeignDataContext {

    public partial class GetForeignTranDtlRollResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}