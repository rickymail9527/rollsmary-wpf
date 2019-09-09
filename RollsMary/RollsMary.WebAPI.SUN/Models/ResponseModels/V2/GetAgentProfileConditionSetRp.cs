using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    ///18.3.1 Get Agent Profile Condition Set  下線戶口條件設定
    /// </summary>
    public class GetAgentProfileConditionSetRp : ResponseBaseModel {
        private GetAgentProfileConditionSetDataModel _data = new GetAgentProfileConditionSetDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileConditionSetDataModel Data {
            get { return _data; }
            set { _data = value; }
        }
    }

    public class GetAgentProfileConditionSetDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        /// <summary>
        /// API區分自己&下線, 以方便Update
        /// </summary>
        //[JsonProperty(PropertyName = "useDefaultSet")]
        //public string UseDefaultSet { get; set; }
        //[JsonProperty(PropertyName = "callBeforeMarker")]
        //public string CallBeforeMarker { get; set; }

        //[JsonProperty(PropertyName = "creditAmout")]
        //public decimal CreditAmout { get; set; }

        //[JsonProperty(PropertyName = "creditAmoutTemp")]
        //public decimal CreditAmoutTemp { get; set; }

        //[JsonProperty(PropertyName = "creditStatus")]
        //public string CreditStatus { get; set; }

        //[JsonProperty(PropertyName = "holdCredit")]
        //public string HoldCredit { get; set; }

        [JsonProperty(PropertyName = "markerReturnDay")]
        public int? MarkerReturnDay { get; set; }

        [JsonProperty(PropertyName = "isMappingAssistantContact")]
        public string IsMappingAssistantContact { get; set; }

        //[JsonProperty(PropertyName = "callBeforeChipIAndWithDrawCash")]
        //public string CallBeforeChipIAndWithDrawCash { get; set; }

        [JsonProperty(PropertyName = "isReceiveCashCheckInSMS")]
        public string IsReceiveCashCheckInSMS { get; set; }
        //2019-06-18 去掉接收現金離場信息
        //[JsonProperty(PropertyName = "isReceiveCashCheckOutSMS")]
        //public string IsReceiveCashCheckOutSMS { get; set; }

        [JsonProperty(PropertyName = "isReceivePromoSMS")]
        public string IsReceivePromoSMS { get; set; }

        [JsonProperty(PropertyName = "defaultMarkerReturnDay")]
        public int? DefaultMarkerReturnDay { get; set; }

    }
}