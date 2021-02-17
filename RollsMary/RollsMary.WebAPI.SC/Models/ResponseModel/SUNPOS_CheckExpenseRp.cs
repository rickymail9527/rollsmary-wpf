using Newtonsoft.Json;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.SC.Models.ResponseModel {
    public class SUNPOS_CheckExpenseRp : SUNPOS_BaseModel {
        [JsonProperty(PropertyName = "detail")]
        public SUNPOS_CheckExpenseDetail[] wDetail { get; set; }
    }
}

public class SUNPOS_CheckExpenseDetail {
    [JsonProperty(PropertyName = "agent_codein")]
    public string agent_codein { get; set; }

    [JsonProperty(PropertyName = "btm_card_no")]
    public string btm_card_no { get; set; }

    [JsonProperty(PropertyName = "currency")]
    public string currency { get; set; }

    [JsonProperty(PropertyName = "amount")]
    public decimal amount { get; set; }

    [JsonProperty(PropertyName = "tx_type")]
    public string tx_type { get; set; }

    [JsonProperty(PropertyName = "pos_position")]
    public string pos_position { get; set; }

    [JsonProperty(PropertyName = "exp_remarks")]
    public string exp_remarks { get; set; }
}