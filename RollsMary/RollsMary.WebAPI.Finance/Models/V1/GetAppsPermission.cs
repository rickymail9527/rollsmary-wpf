using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentSelfPermissionRt {
        [JsonProperty(PropertyName = "agentLogin")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "agentTypeCd")]
        public string AgentTypeCd { get; set; }

        [JsonProperty(PropertyName = "agentAuthIdentity")]
        public string AgentAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "agentCharacter")]
        public string AgentCharacter { get; set; }

        [JsonProperty(PropertyName = "countryDialingCd")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "isPrivatePermission")]
        public bool isPrivatePermission { get; set; }

    }
    public class GetAgentPermission : BaseReponseModel {
        private List<string> _appPermissionsLst = new List<string>();
        [JsonProperty(PropertyName = "appPermissions")]
        public List<string> appPermissions { get { return _appPermissionsLst; } set { _appPermissionsLst = value; } }

        private List<string> _selfActivePermissionsLst = new List<string>();
        [JsonProperty(PropertyName = "shortcutPermissions")]
        public List<string> shortcutPermissions { get { return _selfActivePermissionsLst; } set { _selfActivePermissionsLst = value; } }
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