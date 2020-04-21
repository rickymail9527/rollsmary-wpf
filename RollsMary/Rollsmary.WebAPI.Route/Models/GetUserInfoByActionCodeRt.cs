using Newtonsoft.Json;

namespace Rollsmary.WebAPI.Route.Models.ApiSUNERP {
    public class GetUserInfoByActionCodeRt {
        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }

    public class GetUserInfoByActionCodeRp : ApiResponseBase {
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