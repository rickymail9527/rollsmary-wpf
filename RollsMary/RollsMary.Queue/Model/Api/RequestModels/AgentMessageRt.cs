using Newtonsoft.Json;

namespace RollsMary.Queue.Model.Api.RequestModels {
    public class AgentMessageRt {
        [JsonProperty(PropertyName = "appsId")]
        public string appsId { get; set; }

        [JsonProperty(PropertyName = "messageId")]
        public string messageId { get; set; }

        [JsonProperty(PropertyName = "languageCd")]
        public string languageCd { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        public string agentExternalId { get; set; }

        [JsonProperty(PropertyName = "countryDialingCd")]
        public string countryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string phoneNo { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public string actionType { get; set; }

        [JsonProperty(PropertyName = "extra")]
        public string extra { get; set; }

        [JsonProperty(PropertyName = "typeCd")]
        public string typeCd { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string appType { get; set; }
    }
}
