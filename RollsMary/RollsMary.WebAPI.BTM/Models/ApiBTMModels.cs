using Newtonsoft.Json;
using System.ComponentModel.DataAnnotations;

namespace RollsMary.WebAPI.BTM.Models {

    #region Request Models 
    public class GetAgentInfoByQRRt {
        [JsonProperty(PropertyName = "qr_string")]
        public string wQRString { get; set; }
    }

    public class SubmitExpenseRt {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "btm_card_no")]
        public string wBTMCardNo { get; set; }
        [JsonProperty(PropertyName = "currency")]
        public string wCurrency { get; set; }
        [JsonProperty(PropertyName = "amount")]
        public string wAmount { get; set; }
        [JsonProperty(PropertyName = "tx_type")]
        public string wTxType { get; set; }
        [JsonProperty(PropertyName = "pos_position")]
        public string wPosPosition { get; set; }
        [JsonProperty(PropertyName = "exp_remarks")]
        public string wExpRemarks { get; set; }
    }

    public class CheckExpenseRt {
        [Required]
        [JsonProperty(PropertyName = "request_id")]
        public long wRequestId { get; set; }
    }

    public class CheckAgentPointRt {
        [Required]
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }
    }

    public class NotifyBTMExpenseRt {
        [JsonProperty(PropertyName = "request_id")]
        public string wRequestId { get; set; }
        [JsonProperty(PropertyName = "code")]
        public string wCode { get; set; }
    }

    #endregion

    #region Response Models 

    public class GetAgentInfoByQRRp : BTMApiResponseBase {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "agent_codein_auth")]
        public string wAgentCodeIn_Auth { get; set; }
        [JsonProperty(PropertyName = "agent_code")]
        public string wAgentCode { get; set; }
        [JsonProperty(PropertyName = "identity")]
        public string wIdentity { get; set; }
        [JsonProperty(PropertyName = "agent_name")]
        public string wAgentName { get; set; }
    }

    public class SubmitExpenseRp : BTMApiResponseBase {
        [JsonProperty(PropertyName = "request_id")]
        public string wRequestId { get; set; }
    }

    public class CheckExpenseRp : BTMApiResponseBase {
    }

    public class CheckAgentPointRp : BTMApiResponseBase {
        [JsonProperty(PropertyName = "tx_i_remain_amount")]
        public decimal wOutstandingPoints { get; set; }
        [JsonProperty(PropertyName = "tx_o_remain_amount")]
        public decimal wOutstandingShoping { get; set; }
    }

    public class BTMApiResponseBase {
        public int wCode { get; set; }
        [JsonProperty(PropertyName = "message")]
        public string wMessage { get; set; }
    }
    #endregion
}