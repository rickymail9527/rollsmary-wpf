using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels {
    public class GetAgentInfoByQRRp : SUNCRMApiResponseBase {
        [JsonProperty("agent_codein")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty("agent_code")]
        public string wAgentCode { get; set; }
        [JsonProperty("agent_name")]
        public string wAgentName { get; set; }
    }
}