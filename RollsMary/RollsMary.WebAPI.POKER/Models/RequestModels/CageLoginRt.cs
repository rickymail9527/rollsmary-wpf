using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class CageLoginRt {
        [JsonProperty(PropertyName = "login_id")]
        public string LoginID { get; set; }

        [JsonProperty(PropertyName = "login_pw")]
        public string LoginPW { get; set; }
    }
}