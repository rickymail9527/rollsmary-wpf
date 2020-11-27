using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetRedeemGiftRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "giftSummaryRID")]
        public long pGiftSummaryRID { get; set; }

        [JsonProperty(PropertyName = "giftTicketRID")]
        public long pGiftTicketRID { get; set; }

    }

    public class SetRedeemGiftRp {
        [JsonProperty(PropertyName = "giftSummaryRID")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "isUnlimited")]
        public bool IsUnlimited { get; set; }
        [JsonProperty(PropertyName = "remainingQty")]
        public int RemainingQty { get; set; }
        [JsonProperty(PropertyName = "giftTranNo")]
        public string GiftTranNo { get; set; }
        [JsonProperty(PropertyName = "errCode")]
        public int ErrCode { get; set; }
        [JsonProperty(PropertyName = "errMsg")]
        public string ErrMsg { get; set; }
    }

}