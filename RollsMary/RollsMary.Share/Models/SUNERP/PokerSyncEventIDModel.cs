using Newtonsoft.Json;

namespace RollsMary.Share.Models.SUNERP {
    public class PokerSyncEventIDModel {
        [JsonProperty(PropertyName = "code")]
        public string code { get; set; }

        [JsonProperty(PropertyName = "msg")]
        public string message { get; set; }

        [JsonProperty(PropertyName = "eventId")]
        public string PokaiAppRID { get; set; }
    }
}
