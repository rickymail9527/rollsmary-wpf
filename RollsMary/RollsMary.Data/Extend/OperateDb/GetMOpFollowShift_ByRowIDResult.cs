using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetMOpFollowShift_ByRowIDResult {
        private string _wUpdCName;
        [DataMember]
        public string wUpdByCName {
            get { return _wUpdCName; }
            set { _wUpdCName = value; }
        }

        private char _RecordState;
        [DataMember]
        public char RecordState {
            get { return _RecordState; }
            set { _RecordState = value; }
        }
    }
}
