using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {

    public class AgentLoginChatRoomRt
    {
        [JsonProperty(PropertyName = "agentLogin")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string AppsId { get; set; }

        [JsonProperty(PropertyName = "languageCd")]
        public string LanguageCd { get; set; }

        [JsonProperty(PropertyName = "agentDefaultChatUsers")]
        public string AgentDefaultChatUsers { get; set; }
    }

    public class AgentLoginChatRoomRp : BaseReponseModel
    {
        [JsonProperty(PropertyName = "userId")]
        public string UserId { get; set; }

        [JsonProperty(PropertyName = "authToken")]
        public string AuthToken { get; set; }
    }

    public class GetRocketChatAgentListRt
    {
        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
    }

    public class GetChatAgentListRt
    {
        private List<string> _followLst = new List<string>();
        [JsonProperty(PropertyName = "agentFollows")]
        public List<string> AgentFollows { get { return _followLst; } set { _followLst = value; } }

        private List<string> _authLst = new List<string>();
        [JsonProperty(PropertyName = "agentAuths")]
        public List<string> AgentAuths { get { return _authLst; } set { _authLst = value; } }
    }

    public class GetRocketChatAgentListRp : BaseReponseModel
    {
        private List<RocketChatAgentInfo> _userLst = new List<RocketChatAgentInfo>();
        [JsonProperty(PropertyName = "users")]
        public List<RocketChatAgentInfo> Users { get { return _userLst; } set { _userLst = value; } }
    }

    public class RocketChatAgentInfo
    {
        [JsonProperty(PropertyName = "_id")]
        public string AgentId { get; set; }

        [JsonProperty(PropertyName = "username")]
        public string AgentUsername { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string Status { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string Name { get; set; }

    }
}