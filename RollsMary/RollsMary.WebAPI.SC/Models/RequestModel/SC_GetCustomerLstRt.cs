using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    public class SC_GetCustomerLstRt {
        [JsonProperty("agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }
}