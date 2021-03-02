using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentBySearchStrRt : BaseRt {
        [JsonProperty(PropertyName = "agentCode")]
        public string pAgentCode { get; set; }
    }
    public class GetAgentBySearchStrRp {

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wCName { get; set; }


    }
}