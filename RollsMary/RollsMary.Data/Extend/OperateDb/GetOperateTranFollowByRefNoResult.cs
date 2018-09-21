using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOperateTranFollowByRefNoResult {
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

        private string _wFollowByCName;
        [DataMember]
        public string wFollowByCName {
            get { return _wFollowByCName; }
            set { _wFollowByCName = value; }
        }
    }
}
