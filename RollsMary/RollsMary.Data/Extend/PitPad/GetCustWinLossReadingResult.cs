using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.PitPadContext {
    public partial class GetCustWinLossReadingResult {
        private string __recordState;

        [DataMember]
        public string RecordState {
            get { return __recordState; }
            set { __recordState = value; }
        }
    }
}
