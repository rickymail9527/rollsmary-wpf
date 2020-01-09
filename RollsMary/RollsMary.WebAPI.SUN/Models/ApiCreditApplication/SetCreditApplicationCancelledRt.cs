using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [Validator(typeof(SetCreditApplicationCancelledRtValidator))]
    public class SetCreditApplicationCancelledRt
    {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}