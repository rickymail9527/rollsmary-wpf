using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class LogoutAndExpireCurrentJWTTokenRt {

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }

    }

    public class LogoutAndExpireCurrentJWTTokenRp {
        //[JsonProperty(PropertyName = "token")]
        //public string token { get; set; }

    }

}