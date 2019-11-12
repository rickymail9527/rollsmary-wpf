using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    public class GetAgentCreditSummary
    {
        [JsonProperty("directCreditAmt")]
        public decimal? DirectCreditAmt { get; set; }
        [JsonProperty("TempCreditAmt")]
        public decimal? TempCreditAmt { get; set; }
        [JsonProperty("TotalCreditDebitAmt")]
        public decimal? TotalCreditDebitAmt { get; set; }
        [JsonProperty("loyalityRating")]
        public string LoyalityRating { get; set; }
    }
}