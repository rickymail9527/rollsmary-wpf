using System;
using Newtonsoft.Json;


namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class GetRollingTop3ByPeriodRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("startGamingDate")]
        public DateTime StartGamingDate { get; set; }
        [JsonProperty("endGamingDate")]
        public DateTime EndGamingDate { get; set; }

    }
}