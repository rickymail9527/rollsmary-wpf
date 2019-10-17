using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class GetCageDetailsRp {
        [JsonProperty(PropertyName = "cageUserRid")]
        public long UsrRid { get; set; }

        [JsonProperty(PropertyName = "cageUserId")]
        public string UsrLoginId { get; set; }

        [JsonProperty(PropertyName = "cageUserCName")]
        public string UsrCName { get; set; }
    }
}
