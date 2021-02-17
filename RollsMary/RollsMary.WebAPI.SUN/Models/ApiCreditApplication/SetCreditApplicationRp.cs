using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    public class SetCreditApplicationRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public ResultDataModel CreditApplicationResult { get; set; }
    }
}