using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class GetPokerPlayerSummaryRp {
        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "avg_capital_count")]
        public decimal AvgCapitalCount { get; set; }

        [JsonProperty(PropertyName = "avg_stay_time")]
        public decimal AvgStayTime { get; set; }

        [JsonProperty(PropertyName = "total_capital_count")]
        public decimal TotalCapitalCount { get; set; }

        [JsonProperty(PropertyName = "total_stay_time")]
        public decimal TotalStayTime { get; set; }

        [JsonProperty(PropertyName = "game_count")]
        public int GameCount { get; set; }

        [JsonProperty(PropertyName = "win_count")]
        public int WinCount { get; set; }

        [JsonProperty(PropertyName = "loss_count")]
        public int LossCount { get; set; }

        [JsonProperty(PropertyName = "upd_dt")]
        public DateTime? UpdBT { get; set; }
    }
}