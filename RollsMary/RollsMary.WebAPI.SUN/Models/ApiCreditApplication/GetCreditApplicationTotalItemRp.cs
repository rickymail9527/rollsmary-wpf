using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using RollsMary.Share.Global.Constants;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [JsonObject]
    public class GetCreditApplicationTotalItemRp
    {
        private CreditApplicationStatus _key;
        [JsonProperty("key")]
        [JsonConverter(typeof(StringEnumConverter))]
        public CreditApplicationStatus Key {
            get {
                if(_key == CreditApplicationStatus.UNKNOWN)
                    _key = (CreditApplicationStatus)RecStatus;
                return _key;
            }
        }
        [JsonIgnore]
        public char RecStatus { get; set; }
        [JsonIgnore]
        public bool IsOnlyApproverRole { get; set; }
        [JsonProperty("total")]
        public int Total { get; set; }
    }
}