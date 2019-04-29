using Newtonsoft.Json;

namespace RollsMary.WebAPI.RoliPad.Models.RequestModels {
    public class CheckAuthCodeRt {

        [JsonProperty(PropertyName = "wCompNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "wActionCode")]
        public string wActionCode { get; set; }
    }


}