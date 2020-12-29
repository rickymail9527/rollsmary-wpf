using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class GetRollTranForUpdateByCageResult {
        private string _wAgentCardCode;
        private string _wAgentCardCodeDisplay;

        [DataMember]
        public string wAgentCardCode {
            get {
                return string.Format("{0}{1}", wAgentCode_Display, wCardCode);
            }
            set { _wAgentCardCode = value; }
        }

        [DataMember]
        public string wAgentCardCodeDisplay {
            get {
                return _wAgentCardCodeDisplay;
            }
            set { _wAgentCardCodeDisplay = wAgentCode_Display + wCardCode; }
        }
    }
}