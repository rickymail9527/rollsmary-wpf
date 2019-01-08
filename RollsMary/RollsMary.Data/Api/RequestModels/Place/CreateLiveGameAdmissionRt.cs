using Newtonsoft.Json;

namespace RollsMary.Data.Api.RequestModels.Place {
    public class CreateLiveGameAdmissionRt {
        [JsonProperty(PropertyName = "agentExternalId")]
        public string agentExternalId { get; set; }

        [JsonProperty(PropertyName = "agentLogin")]
        public string agentLogin { get; set; }

        [JsonProperty(PropertyName = "agentName")]
        public string agentName { get; set; }

        [JsonProperty(PropertyName = "memberExternalId")]
        public long memberExternalId { get; set; }

        [JsonProperty(PropertyName = "memberName")]
        public string memberName { get; set; }

        [JsonProperty(PropertyName = "referenceId")]
        public long referenceId { get; set; }

        [JsonProperty(PropertyName = "zoneCd")]
        public string zoneCd { get; set; }
    }
}
