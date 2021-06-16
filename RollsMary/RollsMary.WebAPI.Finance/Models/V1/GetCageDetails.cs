using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetCageDetailsRt {
        [JsonProperty(PropertyName = "cageUserId")]
        public string pUsrId { get; set; }
    }

    public class GetCageDetailsRp {
        [JsonProperty(PropertyName = "cageUserRid")]
        public long UsrRid { get; set; }

        [JsonProperty(PropertyName = "cageUserId")]
        public string UsrLoginId { get; set; }

        [JsonProperty(PropertyName = "cageUserCName")]
        public string UsrCName { get; set; }
    }
}