using Newtonsoft.Json;
using System;

namespace RollsMary.Share.Models {
    public class SettleItemSetLstV2ExParamModel {
        [JsonProperty(PropertyName = "compNo")]
        public string CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string YearMth { get; set; }

        [JsonProperty(PropertyName = "rollTypeCode")]
        public string RollTypeCode { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string Status { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentSrcMode")]
        public string AgentSrcMode { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "agentEName")]
        public string AgentEName { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "lang")]
        public string Lang { get; set; }

        [JsonProperty(PropertyName = "openFrDate")]
        public DateTime? OpenFrDate { get; set; }

        [JsonProperty(PropertyName = "OpenToDate")]
        public DateTime? OpenToDate { get; set; }

        [JsonProperty(PropertyName = "commRate")]
        public double? CommRate { get; set; }

        [JsonProperty(PropertyName = "drinkRate")]
        public double? DrinkRate { get; set; }

        [JsonProperty(PropertyName = "rollingOnly")]
        public string RollingOnly { get; set; }

        [JsonProperty(PropertyName = "lineGrp")]
        public string LineGrp { get; set; }
    }
}
