using Newtonsoft.Json;


namespace RollsMary.Queue.Model.Api.RequestModels {
    public class FundInBPlayInfoRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long admissionId { get; set; }

        [JsonProperty(PropertyName = "bPlayRatio")]
        public decimal bPlayRatio { get; set; }

        [JsonProperty(PropertyName = "bPlayRefNo")]
        public string bPlayRefNo { get; set; }

        [JsonProperty(PropertyName = "operateRefNo")]
        public string operateRefNo { get; set; }
    }
}
