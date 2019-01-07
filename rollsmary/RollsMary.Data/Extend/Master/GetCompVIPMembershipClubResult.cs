using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MasterContext {
    public partial class GetCompVIPMembershipClubResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}
