using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 4. Set Agent Profile DefaultSet 下線預設條件
    /// </summary>
    public class SetAgentProfileDefaultSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "callBeforeIOU")]
        public string CallBeforeIOU { get; set; }

        [JsonProperty(PropertyName = "notifyRollingCash")]
        public string NotifyRollingCash { get; set; }

        [JsonProperty(PropertyName = "receivePromoSMS")]
        public string ReceivePromoSMS { get; set; }

        [JsonProperty(PropertyName = "allowChipInvoice")]
        public string AllowChipInvoice { get; set; }

        [JsonProperty(PropertyName = "allowWithdrawWin")]
        public string AllowWithdrawWin { get; set; }

        [JsonProperty(PropertyName = "creditAmt")]
        public decimal CreditAmt { get; set; }
        [JsonProperty(PropertyName = "creditDay")]
        public int CreditDay { get; set; }
        [JsonProperty(PropertyName = "mthEndComm")]
        public decimal MthEndComm { get; set; }
        [JsonProperty(PropertyName = "mthEndSharePoint")]
        public decimal MthEndSharePoint { get; set; }
        [JsonProperty(PropertyName = "mthEndNoSharePoint")]
        public decimal MthEndNoSharePoint { get; set; }
    }
}