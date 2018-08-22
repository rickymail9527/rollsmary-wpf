using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.IVRContext {
    public partial class GetIVRActionVerifyRequestByRowIDResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}
