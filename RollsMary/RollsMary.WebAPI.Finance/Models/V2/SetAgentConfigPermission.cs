using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetAgentConfigPermissionRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }


        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        private List<string> _permissions = new List<string>();
        [JsonProperty(PropertyName = "agentPermission")]
        public List<AgentConfigPermissionModel> PermissionLst { get; set; }

        public SetAgentConfigPermissionRt() {
            PermissionLst = new List<AgentConfigPermissionModel>();
        }

        public class AgentConfigPermissionModel {
            [JsonProperty(PropertyName = "permissions")]
            public string permissions { get; set; }
        }


        //[JsonProperty(PropertyName = "agentLogin")]
        //public string AgentCode { get; set; }

        //[JsonProperty(PropertyName = "agentExternalId")]
        //public string AgentCodeIn { get; set; }

        //[JsonProperty(PropertyName = "agentName")]
        //public string AgentCName { get; set; }

        //[JsonProperty(PropertyName = "agentTypeCd")]
        //public string AgentTypeCd { get; set; }

        //[JsonProperty(PropertyName = "authIdentity")]
        //public string AuthIdentity { get; set; }

        //[JsonProperty(PropertyName = "permissions")]
        //public string Permissions { get; set; }

        //private List<string> _permissions = new List<string>();
        //[JsonProperty(PropertyName = "permissions")]
        //public List<string> Permissions { get { return _permissions; } set { _permissions = value; } }

    }

    public class SetAgentConfigPermissionModel {
        [JsonProperty(PropertyName = "agentLogin")]
        //public string AgentCode { get; set; }
        public string agentLogin { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        //public string AgentCodeIn { get; set; }
        public string agentExternalId { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string phoneNo { get; set; }


        [JsonProperty(PropertyName = "countryDialingCd")]
        public string countryDialingCd { get; set; }

        [JsonProperty(PropertyName = "permissions")]
        //public string Permissions { get; set; }
        public List<string> permissions { get; set; }
    }

    public class SetAgentConfigPermissionRp{
    }

}