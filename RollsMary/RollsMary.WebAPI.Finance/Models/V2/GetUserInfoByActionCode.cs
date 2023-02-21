using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetUserInfoByActionCodeRt : BaseRt {
        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }

    public class GetUserInfoByActionCodeRp {
        [JsonProperty(PropertyName = "userRid")]
        public long UserRID { get; set; }

        [JsonProperty(PropertyName = "userId")]
        public string UserID { get; set; }

        [JsonProperty(PropertyName = "userName")]
        public string UserName { get; set; }
    }
}