using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2  {
    public class GetPrivateAccConfigPermissionRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

    }

    public class GetPrivateAccConfigPermissionModel {
        [JsonProperty(PropertyName = "agentLogin")]
        //public string AgentCode { get; set; }
        public string agentLogin { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        //public string AgentCodeIn { get; set; }
        public string agentExternalId { get; set; }

        [JsonProperty(PropertyName = "agentName")]
        //public string AgentCName { get; set; }
        public string agentName { get; set; }

        [JsonProperty(PropertyName = "agentTypeCd")]
        //public string AgentTypeCd { get; set; }
        public string agentTypeCd { get; set; }

        [JsonProperty(PropertyName = "agentAuthIdentity")]
        //public string AgentAuthIdentity { get; set; }
        public string agentAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "countryDialingCd")]
        //public string AgentTypeCd { get; set; }
        public string countryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        //public string AgentAuthIdentity { get; set; }
        public string phoneNo { get; set; }


        [JsonProperty(PropertyName = "permissions")]
        //public string Permissions { get; set; }
        public List<string> permissions { get; set; }
    }

    public class GetPrivateAccConfigPermissionRp {
        private List<PermissionCdModel> _appPermissionsLst = new List<PermissionCdModel>();
        [JsonProperty(PropertyName = "appPermissions")]
        public List<PermissionCdModel> permissionsLst { get { return _appPermissionsLst; } set { _appPermissionsLst = value; } }
    }

}