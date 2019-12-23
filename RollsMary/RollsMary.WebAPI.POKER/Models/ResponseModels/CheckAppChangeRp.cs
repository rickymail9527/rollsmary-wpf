using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class CheckAppChangeRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "is_enable")]
        public string IsEnable { get; set; }

        [JsonProperty(PropertyName = "check_version_android")]
        public string CheckVersion_Android { get; set; }

        [JsonProperty(PropertyName = "check_version_ios")]
        public string CheckVersion_IOS{ get; set; }
    }
}