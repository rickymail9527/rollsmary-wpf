using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class SetTelebetPropsChipTranRt {
        [JsonProperty(PropertyName = "zoneCd")]
        public string ZoneCd { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string YearMth { get; set; }

        [JsonProperty(PropertyName = "eCityPlayType")]
        public string ECityPlayType { get; set; }

        [JsonProperty(PropertyName = "cashChipAmt")]
        public decimal CashChipAmt { get; set; }

        [JsonProperty(PropertyName = "NNChipAmt")]
        public decimal NNChipAmt { get; set; }

        [JsonProperty(PropertyName = "refRid")]
        public long RefRid { get; set; }
    }
}