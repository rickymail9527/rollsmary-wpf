using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.6.2 Get Agent Profile SelfConditionSet    下線獨立戶口設置 （本戶口設定）
    /// </summary>
    public class GetAgentProfileSelfConditionSetRp : ResponseBaseModel {
        private GetAgentProfileSelfConditionSetDataModel _data = new GetAgentProfileSelfConditionSetDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileSelfConditionSetDataModel Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileSelfConditionSetDataModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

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

        //[JsonProperty(PropertyName = "isReceiveCashCheckOutSMS")]
        //public string IsReceiveCashCheckOutSMS { get; set; }

        [JsonProperty(PropertyName = "isReceivePromoSMS")]
        public string IsReceivePromoSMS { get; set; }


    }
}