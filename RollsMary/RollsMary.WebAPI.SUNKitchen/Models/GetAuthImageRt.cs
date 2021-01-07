using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUNKitchen.Models {
    public class GetAuthImageRt {
        [JsonProperty("agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetAuthImageRp : ApiResponseBase {
        [JsonProperty("result")]
        public AuthImageData wAuthImage { get; set; }
    }

    public class AuthImageData {
        [JsonProperty("base64Image")]
        public string wData { get; set; }
    }
}