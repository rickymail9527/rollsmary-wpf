using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    [JsonObject]
    public class GetCreditApplicationTotalByStatusRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public List<GetCreditApplicationTotalItemRp> Result { get; set; }
    }
}