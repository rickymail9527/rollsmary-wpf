using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class CageLoginRt {
        [JsonProperty(PropertyName = "loginId")]
        public string LoginID { get; set; }

        [JsonProperty(PropertyName = "loginPw")]
        public string LoginPW { get; set; }
    }
}