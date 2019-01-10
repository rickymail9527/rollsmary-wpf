using Newtonsoft.Json;

namespace RollsMary.Data.RequestModels.Telebet.ScmApi {
    public class FundInCompleteRt {

        [JsonProperty(PropertyName = "admissionId")]
        public long admissionId { get; set; }

        [JsonProperty(PropertyName = "memberLogin")]
        public string memberLogin { get; set; }

        [JsonProperty(PropertyName = "fundInOutId")]
        public long fundInOutId { get; set; }

        [JsonProperty(PropertyName = "externalFundInOutId")]
        public long externalFundInOutId { get; set; }

        [JsonProperty(PropertyName = "isApproved")]
        public bool isApproved { get; set; }

        [JsonProperty(PropertyName = "availableFundInLimit")]
        public decimal availableFundInLimit { get; set; }
    }
}
