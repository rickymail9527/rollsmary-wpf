using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {

    public partial class GetOpFollowShiftLstResult {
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
    }
}
