using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class UpLvlCustLoginRt {
        [JsonProperty(PropertyName = "loginId")]
        public string LoginID { get; set; }

        [JsonProperty(PropertyName = "loginPw")]
        public string LoginPW { get; set; }
    }
}