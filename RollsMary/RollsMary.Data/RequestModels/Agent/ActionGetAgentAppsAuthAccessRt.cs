using Newtonsoft.Json;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class ActionGetAgentAppsAuthAccessRt : BaseRt {

        [DataMember]
        [JsonProperty(PropertyName = "Agent_CodeIn")]
        public string pAgentCodeIn { get; set; }





    }
}
