using Newtonsoft.Json;

namespace RollsMary.Queue.Model.Api.ResponseModels {
    public class PokerSyncEventIDRp {
        [JsonProperty(PropertyName = "code")]
        public string code { get; set; }

        [JsonProperty(PropertyName = "msg")]
        public string message { get; set; }

        [JsonProperty(PropertyName = "eventId")]
        public string PokaiAppRID { get; set; }
    }
}
