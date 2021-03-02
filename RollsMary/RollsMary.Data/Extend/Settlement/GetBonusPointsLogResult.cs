using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {

    public partial class GetBonusPointsLogResult {
        private string _wUpdateStatus;

        [DataMember]
        public string wUpdateStatus {
            get { return _wUpdateStatus; }
            set { _wUpdateStatus = value; }
        }
    }
}