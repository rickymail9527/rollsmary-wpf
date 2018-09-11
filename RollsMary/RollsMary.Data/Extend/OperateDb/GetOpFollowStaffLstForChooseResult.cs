using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOpFollowStaffLstForChooseResult {
        private string _wFollowByCName;
        [DataMember]
        public string wFollowByCName {
            get { return _wFollowByCName; }
            set { _wFollowByCName = value; }
        }

        private string _wTitle;
        [DataMember]
        public string wTitle {
            get { return _wTitle; }
            set { _wTitle = value; }
        }
    }
}
