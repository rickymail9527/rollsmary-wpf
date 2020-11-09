using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SUNERP.PlaceContext {
    public partial class GetFinanceAppsCageInfoResult {
        private string __recordState;

        [DataMember]
        public string RecordState {
            get { return __recordState; }
            set { __recordState = value; }
        }
    }
}
