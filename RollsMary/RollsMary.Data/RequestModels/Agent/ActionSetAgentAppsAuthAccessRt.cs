using Newtonsoft.Json;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class ActionSetAgentAppsAuthAccessRt {
        [DataMember]
        [JsonProperty(PropertyName = "Agent_CodeIn")]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "permissionNames")]
        public string pPermissionNames { get; set; }
    }
}
