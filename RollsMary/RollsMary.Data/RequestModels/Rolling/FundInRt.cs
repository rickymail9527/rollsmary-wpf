using Newtonsoft.Json;

namespace RollsMary.Data.RequestModels.Rolling {
    public class FundInRt {
        [JsonProperty(PropertyName = "systemCd")]
        public string systemCd { get; set; }

        [JsonProperty(PropertyName = "zoneCd")]
        public string zoneCd { get; set; }

        [JsonProperty(PropertyName = "fundInOutId")]
        public long fundInOutId { get; set; }

        [JsonProperty(PropertyName = "regularChip")]
        public decimal regularChip { get; set; }
        [JsonProperty(PropertyName = "rollingChip")]
        public decimal rollingChip { get; set; }
    }
}
