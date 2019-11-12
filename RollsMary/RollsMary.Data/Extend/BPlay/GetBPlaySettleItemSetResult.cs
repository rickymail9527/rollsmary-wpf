using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BPlayDataContext {

    public partial class GetBPlaySettleItemSetResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}