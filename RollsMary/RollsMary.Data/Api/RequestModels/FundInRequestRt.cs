using Newtonsoft.Json;

namespace RollsMary.Data.Api.RequestModels {
    public class FundInRequestRt {
        [JsonProperty(PropertyName = "memberLogin")]
        public string memberLogin { get; set; }

        [JsonProperty(PropertyName = "memberName")]
        public string memberName { get; set; }

        [JsonProperty(PropertyName = "memberExternalId")]
        public long memberExternalId { get; set; }

        [JsonProperty(PropertyName = "memberZoneCd")]
        public string memberZoneCd { get; set; }

        [JsonProperty(PropertyName = "memberCurrencyCd")]
        public string memberCurrencyCd { get; set; }

        [JsonProperty(PropertyName = "countryDialingCd")]
        public string countryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string phoneNo { get; set; }

        [JsonProperty(PropertyName = "isVoiceBetting")]
        public bool isVoiceBetting { get; set; }

        [JsonProperty(PropertyName = "fundInRegularChip")]
        public decimal fundInRegularChip { get; set; }

        [JsonProperty(PropertyName = "fundInRollingChip")]
        public decimal fundInRollingChip { get; set; }

        [JsonProperty(PropertyName = "upperLevelMemberLogin")]
        public string upperLevelMemberLogin { get; set; }

        [JsonProperty(PropertyName = "upperLevelMemberName")]
        public string upperLevelMemberName { get; set; }

        [JsonProperty(PropertyName = "upperLevelMemberExternalId")]
        public long upperLevelMemberExternalId { get; set; }

        [JsonProperty(PropertyName = "agentLogin")]
        public string agentLogin { get; set; }

        [JsonProperty(PropertyName = "agentName")]
        public string agentName { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        public long agentExternalId { get; set; }

        [JsonProperty(PropertyName = "availableFundInLimit")]
        public decimal availableFundInLimit { get; set; }
    }
}
