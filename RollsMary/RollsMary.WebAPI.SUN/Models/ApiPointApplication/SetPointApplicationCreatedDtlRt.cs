using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiPointApplication {
    public class SetPointApplicationCreatedDtlRt {
        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("subType")]
        public string SubType { get; set; }
        [JsonProperty("period")]
        public string Period { get; set; }
    }
}