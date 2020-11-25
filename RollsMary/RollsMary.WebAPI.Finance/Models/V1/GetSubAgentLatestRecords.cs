using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentLatestRecordsRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetSubAgentLatestRecordsRp {
        private List<SubAgentLatestRecordsModel> _Lst = new List<SubAgentLatestRecordsModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SubAgentLatestRecordsModel> Lst { get { return _Lst; } set { _Lst = value; } }

    }
    public class SubAgentLatestRecordsModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "marker")]
        public decimal Marker { get; set; }

        [JsonProperty(PropertyName = "rolling")]
        public decimal Rolling { get; set; }

        [JsonProperty(PropertyName = "comm")]
        public decimal Comm { get; set; }

        [JsonProperty(PropertyName = "drinkShare")]
        public decimal DrinkShare { get; set; }

        [JsonProperty(PropertyName = "drinkWynn")]
        public decimal DrinkWynn { get; set; }

    }

}