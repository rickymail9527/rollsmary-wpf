using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {

    public partial class GetCRMAgentSMSPreferenceResult {        
        private string _wTemplateTypeName = "";

        [DataMember]
        public string wTemplateTypeName {
            get { return _wTemplateTypeName ?? wTemplateType; }
            set { _wTemplateTypeName = value; }
        }       
    }
}