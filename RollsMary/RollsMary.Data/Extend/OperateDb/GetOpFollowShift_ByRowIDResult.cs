using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {

    public partial class GetOpFollowShift_ByRowIDResult {
        private string _wUpdCName;
        [DataMember]
        public string wUpdByCName {
            get { return _wUpdCName; }
            set { _wUpdCName = value; }
        }

        private string _wDutyLocationName;
        [DataMember]
        public string wDutyLocationName {
            get { return _wDutyLocationName; }
            set { _wDutyLocationName = value; }
        }

        private string _wDutySiteName;
        [DataMember]
        public string wDutySiteName {
            get { return _wDutySiteName; }
            set { _wDutySiteName = value; }
        }

        private char _RecordState;
        [DataMember]
        public char RecordState {
            get { return _RecordState; }
            set { _RecordState = value; }
        }

    }
}
