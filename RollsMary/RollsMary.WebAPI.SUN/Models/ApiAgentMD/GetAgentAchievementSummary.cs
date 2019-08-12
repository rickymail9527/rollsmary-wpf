using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetAgentAchievementSummary
    {
        [JsonProperty("createdDate")]
        public DateTime CreatedDate { get; set; }
        [JsonProperty("totalCreatedDays")]
        public double TotalCreatedDays { get; set; }
        [JsonProperty("latest3MonthsTotalRollings")]
        public decimal Latest3MonthsTotalRollings { get; set; }
        [JsonProperty("latest3MonthsTotalWinLosses")]
        public decimal Latest3MonthsTotalWinLosses { get; set; }
    }
}