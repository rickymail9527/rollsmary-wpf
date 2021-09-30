using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class FinAppGetLoginTelAgentListRt : BaseRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }
    }

    public class FinAppGetLoginTelAgentListRp {
        private List<FinAppGetLoginTelAgentListModel> _Lst = new List<FinAppGetLoginTelAgentListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<FinAppGetLoginTelAgentListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class FinAppGetLoginTelAgentListModel {
        private List<string> _permissions = new List<string>();

        [JsonProperty(PropertyName = "parentAgentCodeIn")]
        public string ParentAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "parentAgentLoginId")]
        public string ParentAgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "parentAgentCode")]
        public string ParentAgentCode { get; set; }

        [JsonProperty(PropertyName = "parentAgentCodeDisplay")]
        public string ParentAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "parentAgentCName")]
        public string ParentAgentCName { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string AgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "accountType")]
        public string AccountType { get; set; }

        [JsonProperty(PropertyName = "accountTypeCName")]
        public string AccountTypeCName { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "isPrivatePwdSet")]
        public string IsPrivatePwdSet { get; set; }

        [JsonProperty(PropertyName = "authCode")]
        public string AuthCode { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string AuthIdentity { get; set; }

        [JsonProperty(PropertyName = "isForSwitchAcct")]
        public bool IsForSwitchAcct { get; set; }

        [JsonProperty(PropertyName = "permissions")]
        public List<string> Permissions { get { return _permissions; } set { _permissions = value; } }
    }
}