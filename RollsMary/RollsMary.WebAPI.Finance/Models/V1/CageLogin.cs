using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class CageLoginRt {
        [JsonProperty(PropertyName = "loginId")]
        public string LoginID { get; set; }

        [JsonProperty(PropertyName = "loginPw")]
        public string LoginPW { get; set; }
    }

    public class CageLoginRp {
        [JsonProperty(PropertyName = "cageUserRid")]
        public long CageUserRID { get; set; }

        [JsonProperty(PropertyName = "cageUserId")]
        public string CageUserID { get; set; }

        [JsonProperty(PropertyName = "cageUserCName")]
        public string CageUserCName { get; set; }

    }
}