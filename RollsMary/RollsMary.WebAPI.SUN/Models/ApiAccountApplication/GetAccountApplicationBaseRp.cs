using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiAccountApplication {
    public abstract class GetAccountApplicationBaseRp : GetAgentApplicationBaseRp {
        [JsonProperty("subTypes")]
        public List<string> SubTypes { get; set; }
    }
}