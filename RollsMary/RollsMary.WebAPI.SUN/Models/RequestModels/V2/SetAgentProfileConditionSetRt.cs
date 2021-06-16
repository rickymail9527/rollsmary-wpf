using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    ///18.3.2 Set Agent Profile Condition Set  下線戶口條件設定
    /// </summary>
    public class SetAgentProfileConditionSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "markerReturnDay")]
        public int MarkerReturnDay { get; set; }

        [JsonProperty(PropertyName = "isMappingAssistantContact")]
        public string IsMappingAssistantContact { get; set; }


        [JsonProperty(PropertyName = "isReceiveCashCheckInSMS")]
        public string IsReceiveCashCheckInSMS { get; set; }

        //2019-06-18 去掉接收現金離場信息
        //[JsonProperty(PropertyName = "isReceiveCashCheckOutSMS")]
        //public string IsReceiveCashCheckOutSMS { get; set; }

        [JsonProperty(PropertyName = "isReceivePromoSMS")]
        public string IsReceivePromoSMS { get; set; }

    }
}