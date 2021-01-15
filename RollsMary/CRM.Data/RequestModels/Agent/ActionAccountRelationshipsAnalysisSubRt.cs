using CRM.Data.DataContext.AgentDataContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class ActionAccountRelationshipsAnalysisSubRt : BaseRt {
        [DataMember]
        public SetAccountRelationshipDownlineSettingsResult pSetAccountRelationshipDownlineSettingsResult { get; set; }

        [DataMember]
        public SetAccountRelationshipUplinerSettingsResult pSetAccountRelationshipUplinerSettingsResult { get; set; }

        [DataMember]
        public SetAccountAnalysisResult pSetAccountAnalysisResult { get; set; }
    }
}
