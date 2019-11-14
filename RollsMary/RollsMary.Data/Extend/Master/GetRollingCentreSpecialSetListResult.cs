using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SUNERP.MasterContext {
    public partial class GetRollingCentreSpecialSetListResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

    }
}
