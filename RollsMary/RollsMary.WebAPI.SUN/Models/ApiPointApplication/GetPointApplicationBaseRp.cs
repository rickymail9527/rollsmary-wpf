using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiPointApplication {
    public abstract class GetPointApplicationBaseRp : GetAgentApplicationBaseRp {
        [JsonProperty("subTypes")]
        public List<string> SubTypes { get; set; }
    }
}