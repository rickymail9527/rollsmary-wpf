using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class GetPokerAgentAddCapitalDtlRp {
        [JsonProperty(PropertyName = "poker_agent_roll_rid")]
        public long PokerAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "poker_centre_rid")]
        public long PokerCentreRID { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal Amount { get; set; }

        [JsonProperty(PropertyName = "chip_amt")]
        public decimal ChipAmt { get; set; }

        [JsonProperty(PropertyName = "comm_amt")]
        public decimal CommAmt { get; set; }

        [JsonProperty(PropertyName = "roll_datetime")]
        public DateTime? RollDT { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "cash_amt")]
        public decimal CashAmt { get; set; }

        [JsonProperty(PropertyName = "iou_amt")]
        public decimal IOUAmt { get; set; }

    }
}