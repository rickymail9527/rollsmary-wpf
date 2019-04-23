using Newtonsoft.Json;

namespace RollsMary.Data.Api.RequestModels {
    public class MemberMaxWinLimitRt {
        [JsonProperty(PropertyName = "addmissionId")]
        public long addmissionId { get; set; }

        [JsonProperty(PropertyName = "maxWinLimit")]
        public decimal maxWinLimit { get; set; }
    }
}
