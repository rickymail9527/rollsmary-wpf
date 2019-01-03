using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.StoreContext {

    public partial class GetRollTranForGroupMarkerInfoResult {
        private string _wAgentCardCodeDisplay;

        [DataMember]
        public string wAgentCardCodeDisplay {
            get {
                return _wAgentCardCodeDisplay;
            }
            set { _wAgentCardCodeDisplay = wAgentCode_Display + wCardCode; }
        }
    }
}