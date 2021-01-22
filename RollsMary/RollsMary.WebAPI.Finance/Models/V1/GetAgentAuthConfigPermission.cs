using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentAuthConfigPermissionRt {
    

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

    }
    
    public class GetAgentAuthConfigPermissionModel {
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


        [JsonProperty(PropertyName = "permissions")]
        //public string Permissions { get; set; }
        public List<string> permissions { get; set; }
    }



    public class GetAgentAuthConfigPermissionRp {


        private List<PermissionCdModel> _appPermissionsLst = new List<PermissionCdModel>();
        [JsonProperty(PropertyName = "appPermissions")]
        public List<PermissionCdModel> permissionsLst { get { return _appPermissionsLst; } set { _appPermissionsLst = value; } }
    }


}