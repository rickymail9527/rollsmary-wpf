using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    [Validator(typeof(SetCreditApplicationDtlRtValidator))]
    public class SetCreditApplicationDtlRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("subType")]
        public string SubType { get; set; }
        [JsonProperty("recordState")]
        public RecordStatus RecordState { get; set; }
    }
}