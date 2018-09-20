using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOperateTranFollowAllMovementsByRefNoResult {
        private string _wFollowByCName { get; set; }
        [DataMember]
        public string wFollowByCName {
            get { return _wFollowByCName; }
            set { _wFollowByCName = value; }
        }
    }
}
