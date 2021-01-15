using CRM.Data.DataContext.AgentDataContext;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class ActionAccountRelationshipsAnalysisSubResult {
        [DataMember]
        public SetAccountRelationshipDownlineSettingsResult pSetAccountRelationshipDownlineSettingsResult { get; set; }

        [DataMember]
        public SetAccountRelationshipUplinerSettingsResult pSetAccountRelationshipUplinerSettingsResult { get; set; }

        [DataMember]
        public SetAccountAnalysisResult pSetAccountAnalysisResult { get; set; }
    }
}
