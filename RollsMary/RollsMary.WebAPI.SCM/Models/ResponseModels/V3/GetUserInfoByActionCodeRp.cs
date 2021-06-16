using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class GetUserInfoByActionCodeRp {
        [JsonProperty(PropertyName = "userRid")]
        public long UserRID { get; set; }

        [JsonProperty(PropertyName = "userId")]
        public string UserID { get; set; }

        [JsonProperty(PropertyName = "userName")]
        public string UserName { get; set; }

        [JsonProperty(PropertyName = "isSCGunner")]
        public char IsSCGunner { get; set; }
    }
}
