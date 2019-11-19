using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class AgentLoginRt {
        [JsonProperty(PropertyName = "areaCode")]
        public string AreaCode { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string PhoneNo { get; set; }

        [JsonProperty(PropertyName = "password")]
        public string Password { get; set; }

        [JsonProperty(PropertyName = "mobileId")]
        public string MobileId { get; set; }
    }
}