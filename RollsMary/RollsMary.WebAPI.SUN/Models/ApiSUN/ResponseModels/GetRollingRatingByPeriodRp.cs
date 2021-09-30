using System.Collections.Generic;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels {
    public class GetRollingRatingByPeriodRp : SUNCRMApiResponseBase {
        [JsonProperty("user")]
        public AgentRollingDtl user { get; set; }

        [JsonProperty("leaderboard")]
        public List<AgentRollingRaing> leaderboard { get; set; }

    }




    public class AgentRollingDtl {

        [JsonProperty("agentCodeIn")]
        public string agentCodeIn { get; set; }

        [JsonProperty("agentCode")]
        public string agentCode { get; set; }

        [JsonProperty("totalRolling")]
        public long? totalRolling { get; set; }

        [JsonProperty("currCode")]
        public string currCode { get; set; }

        [JsonProperty("startGamingDate")]
        public string startGamingDate { get; set; }

        [JsonProperty("endGamingDate")]
        public string endGamingDate { get; set; }
    }


    public class AgentRollingRaing {

        [JsonProperty("ranking")]
        public int? ranking { get; set; }

        [JsonProperty("agentCodeIn")]
        public string agentCodeIn { get; set; }

        [JsonProperty("agentCode")]
        public string agentCode { get; set; }

        [JsonProperty("totalRolling")]
        public long? totalRolling { get; set; }

        [JsonProperty("currCode")]
        public string currCode { get; set; }

        [JsonProperty("startGamingDate")]
        public string startGamingDate { get; set; }

        [JsonProperty("endGamingDate")]
        public string endGamingDate { get; set; }
    }

}