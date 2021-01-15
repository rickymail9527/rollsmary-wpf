using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.StoreContext {
    public partial class GetIVRActionVerifyRequestDtlByRid_StoreResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}
