using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class GetUserInfoByActionCodeRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "userRid")]
        public long UserRID { get; set; }

        [JsonProperty(PropertyName = "userId")]
        public string UserID { get; set; }

        [JsonProperty(PropertyName = "userName")]
        public string UserName { get; set; }
    }
}