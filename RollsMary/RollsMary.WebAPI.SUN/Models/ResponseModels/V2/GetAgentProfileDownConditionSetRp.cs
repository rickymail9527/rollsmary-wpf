using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.6.3 Get Agent Profile DownConditionSet    下線獨立戶口設置 （下線戶口設定）
    /// </summary>
    public class GetAgentProfileDownConditionSetRp : ResponseBaseModel {
        private GetAgentProfileDownConditionSetDataModel _data = new GetAgentProfileDownConditionSetDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileDownConditionSetDataModel Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileDownConditionSetDataModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "isDefaultSetting")]
        public string IsDefaultSetting { get; set; }

        [JsonProperty(PropertyName = "isBeforeMarkerNotify")]
        public string IsBeforeMarkerNotify { get; set; }

        [JsonProperty(PropertyName = "creditAmt")]
        public decimal CreditAmt { get; set; }

        [JsonProperty(PropertyName = "highestCreditAmtCurrMonth")]
        public decimal? HighestCreditAmtCurrMonth { get; set; }

        [JsonProperty(PropertyName = "creditStatus")]
        public string CreditStatus { get; set; }

        [JsonProperty(PropertyName = "isHoldCredit")]
        public string IsHoldCredit { get; set; }

        [JsonProperty(PropertyName = "markerReturnDay")]
        public int? MarkerReturnDay { get; set; }

        [JsonProperty(PropertyName = "isMappingAssistantContact")]
        public string IsMappingAssistantContact { get; set; }

        [JsonProperty(PropertyName = "isChipIOrCashNotify")]
        public string IsChipIOrCashNotify { get; set; }

        [JsonProperty(PropertyName = "isReceiveCashCheckInSMS")]
        public string IsReceiveCashCheckInSMS { get; set; }

        //[JsonProperty(PropertyName = "isReceiveCashCheckOutSMS")]
        //public string IsReceiveCashCheckOutSMS { get; set; }

        [JsonProperty(PropertyName = "isReceivePromoSMS")]
        public string IsReceivePromoSMS { get; set; }

        [JsonProperty(PropertyName = "defaultMarkerReturnDay")]
        public int? DefaultMarkerReturnDay { get; set; }
    }
}