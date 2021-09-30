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
    }
}