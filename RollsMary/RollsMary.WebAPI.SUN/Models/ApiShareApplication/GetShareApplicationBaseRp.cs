using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    public abstract class GetShareApplicationBaseRp : GetAgentApplicationBaseRp {
        [JsonProperty("quantity")]
        public int Quantity { get; set; }
    }
}