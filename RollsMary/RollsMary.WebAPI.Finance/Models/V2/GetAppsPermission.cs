using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentSelfPermissionRt : BaseRt {

        [JsonProperty(PropertyName = "countryDialingCd")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "agentInfoJson")]
        public string AgentInfoJson { get; set; }

    }

    public class AgentInfo {

        [JsonProperty(PropertyName = "AgentExternalId")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "AgentLogin")]
        public string AgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "AgentName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "AgentTypeCd")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "AgentAuthIdentity")]
        public string AuthIdentity { get; set; }

    }

    public class GetAgentPermission : BaseReponseModel {
        private List<string> _appPermissionsLst = new List<string>();
        [JsonProperty(PropertyName = "appPermissions")]
        public List<string> appPermissions { get { return _appPermissionsLst; } set { _appPermissionsLst = value; } }

        //private List<string> _shortcutPermissionsLst = new List<string>();
        //[JsonProperty(PropertyName = "shortcutPermissions")]
        //public List<string> shortcutPermissions { get { return _shortcutPermissionsLst; } set { _shortcutPermissionsLst = value; } }
    }

    public class GetAgentsPermissionRt {
        [JsonProperty(PropertyName = "agentInfoJson")]
        public string AgentInfoJson { get; set; }
    }

    public class GetAgentsPermission : BaseReponseModel {
        [JsonProperty(PropertyName = "agentPermissions")]
        public Dictionary<string, List<string>> AgentPermissions { get; set; }
    }


    public class GetAgentAuthPermission : BaseReponseModel {
        private List<PermissionCdModel> _appPermissionsLst = new List<PermissionCdModel>();
        [JsonProperty(PropertyName = "permissions")]
        public List<PermissionCdModel> permissions { get { return _appPermissionsLst; } set { _appPermissionsLst = value; } }
    }

    public class GetPrivateAccConfigPermission : BaseReponseModel {
        private List<PermissionCdModel> _appPermissionsLst = new List<PermissionCdModel>();
        [JsonProperty(PropertyName = "permissions")]
        public List<PermissionCdModel> permissions { get { return _appPermissionsLst; } set { _appPermissionsLst = value; } }
    }


    public class PermissionCdModel {
        // For API error response
        [JsonProperty(PropertyName = "featureCd")]
        public string featureCd { get; set; }

        [JsonProperty(PropertyName = "isActive")]
        public bool isActive { get; set; }
    }

    public class BaseReponseModel {
        // For API error response
        [JsonProperty(PropertyName = "code")]
        public int code { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string message { get; set; }
    }
}