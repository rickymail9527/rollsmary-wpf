using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.CRMBarContext {

    public partial class SUNCRM_GetAgentProfileResult {
        private string _wAgentColor = "";
        private string _wRelationAcCount = "";

        [DataMember]
        public string wAgentColor {
            get { return _wAgentColor; }
            set { _wAgentColor = value; }
        }

        [DataMember]
        public string wRelationAcCount {
            get { return _wRelationAcCount; }
            set { _wRelationAcCount = value; }
        }

    }
}