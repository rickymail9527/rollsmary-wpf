using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetGiftTranDtlRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "giftSummaryRID")]
        public long pGiftSummaryRID { get; set; }

        [JsonProperty(PropertyName = "giftTicketRID")]
        public long pGiftTicketRID { get; set; }

        [JsonProperty(PropertyName = "langCd")]
        public string pLangCd { get; set; }
    }

    public class GetGiftTranDtlRp {

        [JsonProperty(PropertyName = "giftSummaryRID")]
        public long GiftSummaryRID { get; set; }

        [JsonProperty(PropertyName = "giftTicketRID")]
        public long GiftTicketRID { get; set; }

        [JsonProperty(PropertyName = "giftTicketAcctType")]
        public string GiftTicketAcctType { get; set; }

        [JsonProperty(PropertyName = "isUnlimited")]
        public System.Nullable<bool> IsUnlimited { get; set; }

        [JsonProperty(PropertyName = "usedQty")]
        public System.Nullable<int> UsedQty { get; set; }

        [JsonProperty(PropertyName = "remainingQty")]
        public System.Nullable<int> RemainingQty { get; set; }

        [JsonProperty(PropertyName = "issuseRule")]
        public string IssuseRule { get; set; }

        [JsonProperty(PropertyName = "expiryDT")]
        public System.Nullable<System.DateTime> ExpiryDT { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string Name { get; set; }

        [JsonProperty(PropertyName = "content")]
        public string Content { get; set; }

        [JsonProperty(PropertyName = "termAndCondition")]
        public string TermAndCondition { get; set; }

        [JsonProperty(PropertyName = "fileData")]
        public System.Data.Linq.Binary FileData { get; set; }

    }
}