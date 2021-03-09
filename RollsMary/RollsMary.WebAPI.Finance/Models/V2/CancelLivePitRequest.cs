using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class CancelLivePitRequestRt : BaseRt {
        [JsonProperty(PropertyName = "uuid")]
        public string pUUID { get; set; }

    }

    public class CancelLivePitRequestRp {

    }
}