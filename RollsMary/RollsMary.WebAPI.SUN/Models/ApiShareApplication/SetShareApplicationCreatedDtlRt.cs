using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    public class SetShareApplicationCreatedDtlRt {
        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("quantity")]
        public int Quantity { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
    }
}