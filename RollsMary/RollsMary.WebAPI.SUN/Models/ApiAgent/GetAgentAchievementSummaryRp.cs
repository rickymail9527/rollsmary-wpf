using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    public class GetAgentAchievementSummaryRp :  SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public GetAgentAchievementSummary Result { get; set; }
    }
}