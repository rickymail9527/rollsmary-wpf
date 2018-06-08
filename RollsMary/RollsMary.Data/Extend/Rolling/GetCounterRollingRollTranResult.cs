using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class GetCounterRollingRollTranResult {
        private string _wAgentCardCodeDisplay;

        [DataMember]
        public string wAgentCardCodeDisplay {
            get {
                return _wAgentCardCodeDisplay;
            }
            set { _wAgentCardCodeDisplay = wAgentCode_Display + wCardCode; }
        }

        [DataMember]
        private char _wIsOfflineData = 'N';
        public char wIsOfflineData {
            get {
                return _wIsOfflineData;
            }
            set {
                _wIsOfflineData = value;
            }
        }
    }
}