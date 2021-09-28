using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.6.5 Set Agent Profile IndeAgentSelfSet    下線獨立戶口設置 （本戶口設定 儲存）
    /// </summary>
    public class SetAgentProfileIndeAgentSelfSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "isDefaultSetting")]
        public string IsDefaultSetting { get; set; }

        [JsonProperty(PropertyName = "isBeforeMarkerNotify")]
        public string IsBeforeMarkerNotify { get; set; }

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