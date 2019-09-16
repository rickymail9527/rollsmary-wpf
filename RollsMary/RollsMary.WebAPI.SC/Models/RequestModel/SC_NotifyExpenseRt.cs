using Newtonsoft.Json;
using Newtonsoft.Json.Converters;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    public class SC_NotifyExpenseRt {
        [JsonProperty("message")]
        public string message { get; set; }
        [JsonProperty("request_id")]
        public long requestId { get; set; }
        [JsonProperty("device_id")]
        public string deviceId { get; set; }
        [JsonProperty("code")]
        public int code { get; set; }
        [JsonProperty("agent_codein")]
        public string agent_codein { get; set; }
        [JsonProperty("btm_card_no")]
        public string btm_card_no { get; set; }
        [JsonProperty("currency")]
        public string currency { get; set; }
        [JsonProperty("amount")]
        public decimal amount { get; set; }
        [JsonProperty("tx_type")]
        [JsonConverter(typeof(StringEnumConverter))]
        public EXP_TYPE tx_type { get; set; }
        [JsonProperty("pos_position")]
        public string pos_position { get; set; }
        [JsonProperty("exp_remarks")]
        public string exp_remarks { get; set; }

    }
}