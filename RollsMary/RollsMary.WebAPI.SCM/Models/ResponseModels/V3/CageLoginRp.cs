using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class CageLoginRp {
        [JsonProperty(PropertyName = "cageUserRid")]
        public long CageUserRID { get; set; }

        [JsonProperty(PropertyName = "cageUserId")]
        public string CageUserID { get; set; }

        [JsonProperty(PropertyName = "cageUserCName")]
        public string CageUserCName { get; set; }

    }
}