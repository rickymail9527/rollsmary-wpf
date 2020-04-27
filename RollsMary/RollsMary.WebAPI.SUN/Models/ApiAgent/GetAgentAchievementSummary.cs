using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent {
    public class GetAgentAchievementSummary {
        [JsonProperty("createdDate")]
        public DateTime CreatedDate { get; set; }
        [JsonProperty("totalCreatedDays")]
        public int TotalCreatedDays { get; set; }
        [JsonProperty("latest3MonthsTotalRollings")]
        public decimal Latest3MonthsTotalRollings { get; set; }
        [JsonProperty("latest3MonthsPokerTotalRollings")]
        public decimal Latest3MonthsPokerTotalRollings { get; set; }
        [JsonProperty("latest3MonthsTotalWinLosses")]
        public decimal Latest3MonthsTotalWinLosses { get; set; }
    }
}