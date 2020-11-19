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

    public class GetRocketChatUserListRt
    {
        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
    }

    public class GetChatUserListRt
    {
        private List<string> _mdFollowLst = new List<string>();
        [JsonProperty(PropertyName = "agentMDFollows")]
        public List<string> AgentMDFollows { get { return _mdFollowLst; } set { _mdFollowLst = value; } }

        private List<string> _vipFollowLst = new List<string>();
        [JsonProperty(PropertyName = "agentVIPFollows")]
        public List<string> AgentVIPFollows { get { return _vipFollowLst; } set { _vipFollowLst = value; } }

        private List<string> _authLst = new List<string>();
        [JsonProperty(PropertyName = "agentAuths")]
        public List<string> AgentAuths { get { return _authLst; } set { _authLst = value; } }
    }

    public class GetRocketChatUserListRp : BaseReponseModel
    {
        private List<RocketChatUserInfo> _userLst = new List<RocketChatUserInfo>();
        [JsonProperty(PropertyName = "users")]
        public List<RocketChatUserInfo> Users { get { return _userLst; } set { _userLst = value; } }
    }

    public class RocketChatUserInfo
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