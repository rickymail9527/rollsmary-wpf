using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerLoginAccountRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "id")]
        public int ID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string Status { get; set; }

        [JsonProperty(PropertyName = "users")]
        public List<UserItem> Users { get; set; }

        [JsonProperty(PropertyName = "token")]
        public string Token { get; set; }
    }
}
