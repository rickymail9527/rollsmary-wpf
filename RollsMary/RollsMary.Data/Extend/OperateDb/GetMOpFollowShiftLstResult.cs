using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetMOpFollowShiftLstResult {
        private string _wUpdCName;
        [DataMember]
        public string wUpdByCName {
            get { return _wUpdCName; }
            set { _wUpdCName = value; }
        }
    }
}
