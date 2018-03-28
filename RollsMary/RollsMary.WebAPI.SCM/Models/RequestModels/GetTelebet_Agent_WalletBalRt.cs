using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class GetTelebet_Agent_WalletBalRt {
        [JsonProperty(PropertyName = "pAgentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }
}