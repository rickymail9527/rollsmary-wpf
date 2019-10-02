using Newtonsoft.Json;

namespace RollsMary.Data.Api.RequestModels {
    public class MemberMaxWinLimitRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long admissionId { get; set; }

        [JsonProperty(PropertyName = "maxWinLimit")]
        public decimal maxWinLimit { get; set; }
    }
}
