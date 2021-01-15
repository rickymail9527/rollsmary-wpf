using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAccountApplication {
    public class SetAccountApplicationCreatedDtlRt {
        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("subType")]
        public string SubType { get; set; }
    }
}