using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OthersContext {

    public partial class GetEventDtl_ByEventRidResult {

        private long _tmpRowID = 0;

        [DataMember]
        public long tmpRowID {
            get { return RowID > 0 ? RowID : _tmpRowID; }
            set { _tmpRowID = value; }
        }


        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}