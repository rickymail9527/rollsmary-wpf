using Newtonsoft.Json;
using System;


namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels
{
    public class GetCreditControlFollowReportByAgentCodeInRt
    {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("recDate")]
        public DateTime? RecDate { get; set; }
        
    }
}