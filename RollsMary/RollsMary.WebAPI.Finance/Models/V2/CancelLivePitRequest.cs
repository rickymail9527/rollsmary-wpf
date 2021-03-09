using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class CancelLivePitRequestRt {
        [JsonProperty(PropertyName = "uuid")]
        public string pUUID { get; set; }

    }

    public class CancelLivePitRequestRp {

    }
}