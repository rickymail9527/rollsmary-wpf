using Newtonsoft.Json;

namespace RollsMary.Data.Api.RequestModels {
    public class ModifyBenefitsRt {
        [JsonProperty(PropertyName = "agent_code_in")]
        public string agent_code_in { get; set; }

        [JsonProperty(PropertyName = "id")]
        public long id { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string status { get; set; }

        [JsonProperty(PropertyName = "userEmail")]
        public string userEmail { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string remark { get; set; }
    }
}
