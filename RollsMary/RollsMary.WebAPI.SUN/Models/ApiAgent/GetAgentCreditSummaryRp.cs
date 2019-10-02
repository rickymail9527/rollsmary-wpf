using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    public class GetAgentCreditSummaryRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public GetAgentCreditSummary Result { get; set; }
    }
}