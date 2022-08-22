using System.Collections.Generic;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V4 {
    public class AgentLoginRp {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string AgentID { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentName { get; set; }

        [JsonProperty(PropertyName = "nationality")]
        public string AgentNationality { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string AgentLanguage { get; set; }

        [JsonProperty(PropertyName = "telbCashType")]
        public string TelebetCashType { get; set; }

        [JsonProperty(PropertyName = "isGameOp")]
        public string IsGameOP { get; set; }

        [JsonProperty(PropertyName = "isSysTelbPw")]
        public string IsSysTelbPW { get; set; }

        [JsonProperty(PropertyName = "totCustCnt")]
        public int TotTelbCustCnt { get; set; }

        private List<MemberDataLstDataModel> _MemberDataLst = new List<MemberDataLstDataModel>();
        [JsonProperty(PropertyName = "memberDataList")]
        public List<MemberDataLstDataModel> MemberDataLst { get { return _MemberDataLst; } set { _MemberDataLst = value; } }

        private List<AgentCreditDataModel> _AgentCreditLst = new List<AgentCreditDataModel>();
        [JsonProperty(PropertyName = "agentCreditList")]
        public List<AgentCreditDataModel> AgentCreditLst { get { return _AgentCreditLst; } set { _AgentCreditLst = value; } }

        private List<StoreCashChipDataModel> _StoreCashChipLst = new List<StoreCashChipDataModel>();
        [JsonProperty(PropertyName = "storeCashChipList")]
        public List<StoreCashChipDataModel> StoreCashChipLst { get { return _StoreCashChipLst; } set { _StoreCashChipLst = value; } }

    }

    public class AgentCreditDataModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "agentCreditAmt")]
        public decimal AgentCreditAmt { get; set; }

    }

    public class StoreCashChipDataModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "storeCashChipAmt")]
        public decimal StoreCashChipAmt { get; set; }

    }

    public class MemberDataLstDataModel {

        [JsonProperty(PropertyName = "customerRid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string TelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char CustStatus { get; set; }

    }
}
