using Newtonsoft.Json;

namespace RollsMary.WebAPI.RoliPad.Models.RequestModels {
    public class GetLookupRt {

        [JsonProperty(PropertyName = "wType")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "wUsrLineGrp")]
        public string wUsrLineGrp { get; set; }

        [JsonProperty(PropertyName = "wLangCd")]
        public string wLangCd { get; set; }
    }


}