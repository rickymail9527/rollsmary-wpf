using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {

    public partial class GetCRMAgentSMSPreferenceResult {
        private string _wTemplateTypeName = "";
        private char _wIsEnable = 'T';

        [DataMember]
        public string wTemplateTypeName {
            get { return _wTemplateTypeName ?? wTemplateType; }
            set { _wTemplateTypeName = value; }
        }

        [DataMember]
        public char wIsEnable {
            get { return _wIsEnable; }
            set { _wIsEnable = value; }
        }
    }
}
