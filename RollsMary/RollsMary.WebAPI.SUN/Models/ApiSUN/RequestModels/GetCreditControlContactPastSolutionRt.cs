using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels
{
    public class GetCreditControlContactPastSolutionRt
    {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty("isShowAll")]
        public char IsShowAll { get; set; }
    }
}