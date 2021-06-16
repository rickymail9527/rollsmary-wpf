using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class GameOperatorLoginRp {
        [JsonProperty(PropertyName = "customerRid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string TelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerNumId")]
        public string TelbCustomerNumID { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustName { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string AgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "telbCredit")]
        public decimal TelbCredit { get; set; }

        [JsonProperty(PropertyName = "availCredit")]
        public decimal AvailCredit { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string TelbCurrCode { get; set; }

        [JsonProperty(PropertyName = "isfirstLogin")]
        public char IsFirstLogin { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerRid")]
        public long UpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerId")]
        public string UpLvlCustomerID { get; set; }

        [JsonProperty(PropertyName = "upLvlCustName")]
        public string UpLvlCustName { get; set; }

        [JsonProperty(PropertyName = "telbGameOpAmt")]
        public decimal AmountGameOp { get; set; }
    }
}