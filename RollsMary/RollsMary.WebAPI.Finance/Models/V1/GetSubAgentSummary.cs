using Newtonsoft.Json;
using System;
using System.Collections.Generic;
namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentSummaryRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetSubAgentSummaryRp {
        [JsonProperty(PropertyName = "subDirectDownCount")]
        public int SubDirectDownCount { get; set; }

        [JsonProperty(PropertyName = "subTotCount")]
        public int SubTotalCount { get; set; }

        [JsonProperty(PropertyName = "IOUAmtHKD")]
        public decimal IouAmountHKD { get; set; }

        [JsonProperty(PropertyName = "rollingAPlayHKD")]
        public decimal RollingAPlayHKD { get; set; }

        [JsonProperty(PropertyName = "rollingBPlayHKD")]
        public decimal RollingBPlayHKD { get; set; }

        [JsonProperty(PropertyName = "commHKD")]
        public decimal CommHKD { get; set; }

        [JsonProperty(PropertyName = "drinkShareAmtHKD")]
        public decimal DrinkShareAmtHKD { get; set; }

        [JsonProperty(PropertyName = "drinkNonShareAmtHKD")]
        public decimal DrinkNonShareAmtHKD { get; set; }

    }
}
