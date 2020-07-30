using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    public class SetAgentApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public ResultDataModel AgentApplicationResult { get; set; }
    }
}