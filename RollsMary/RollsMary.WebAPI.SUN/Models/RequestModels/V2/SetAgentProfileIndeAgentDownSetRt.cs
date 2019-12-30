using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.6.7 Set Agent Profile IndeAgentDownSet    下線獨立戶口設置 （下線戶口設定 儲存）
    /// </summary>
    public class SetAgentProfileIndeAgentDownSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "isDefaultSetting")]
        public string IsDefaultSetting { get; set; }

        [JsonProperty(PropertyName = "isBeforeMarkerNotify")]
        public string IsBeforeMarkerNotify { get; set; }

        [JsonProperty(PropertyName = "creditAmout")]
        public decimal CreditAmout { get; set; }

        [JsonProperty(PropertyName = "creditAmoutTemp")]
        public decimal CreditAmoutTemp { get; set; }

        [JsonProperty(PropertyName = "creditStatus")]
        public string CreditStatus { get; set; }

        [JsonProperty(PropertyName = "isHoldCredit")]
        public string IsHoldCredit { get; set; }

        [JsonProperty(PropertyName = "markerReturnDay")]
        public int MarkerReturnDay { get; set; }

        [JsonProperty(PropertyName = "isMappingAssistantContact")]
        public string IsMappingAssistantContact { get; set; }

        [JsonProperty(PropertyName = "isChipIOrCashNotify")]
        public string IsChipIOrCashNotify { get; set; }

        [JsonProperty(PropertyName = "isReceiveCashCheckInSMS")]
        public string IsReceiveCashCheckInSMS { get; set; }

        [JsonProperty(PropertyName = "isReceiveCashCheckOutSMS")]
        public string IsReceiveCashCheckOutSMS { get; set; }

        [JsonProperty(PropertyName = "isReceivePromoSMS")]
        public string IsReceivePromoSMS { get; set; }
    }
}