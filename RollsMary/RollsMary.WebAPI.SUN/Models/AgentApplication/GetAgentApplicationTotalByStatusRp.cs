using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [JsonObject]
    public class GetAgentApplicationTotalByStatusRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public List<GetAgentApplicationTotalItemRp> Result { get; set; }
    }
}