using Newtonsoft.Json;

namespace RollsMary.Data.Api.RequestModels {
    public class BenefitToListRt {
        [JsonProperty(PropertyName = "agent_code_in")]
        public string agent_code_in { get; set; }

    }
}
