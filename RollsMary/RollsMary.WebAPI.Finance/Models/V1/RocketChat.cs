using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {

    public class AgentLoginChatRoomRt
    {
        [JsonProperty(PropertyName = "agentLogin")]
        public string agentLogin { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        public string agentExternalId { get; set; }

        [JsonProperty(PropertyName = "agentName")]
        public string agentName { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string appsId { get; set; }

        [JsonProperty(PropertyName = "languageCd")]
        public string languageCd { get; set; }

        [JsonProperty(PropertyName = "agentDefaultChatUsers")]
        public string AgentDefaultChatUsers { get; set; }
    }

    public class AgentLoginChatRoomRp : BaseReponseModel {
        [JsonProperty(PropertyName = "userId")]
        public string UserId { get; set; }

        [JsonProperty(PropertyName = "authToken")]
        public string AuthToken { get; set; }
    }

    public class GetRocketChatUserListRt {
        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
    }

    public class GetChatUserListRt {
        [JsonProperty(PropertyName = "agentMDFollows")]
        public string AgentMDFollows { get; set; }

        [JsonProperty(PropertyName = "agentVIPFollows")]
        public string AgentVIPFollows { get; set; }

        [JsonProperty(PropertyName = "agentAuths")]
        public string AgentAuths { get; set; }
    }

    public class GetRocketChatUserListRp : BaseReponseModel {
        private List<RocketChatUserInfo> _userLst = new List<RocketChatUserInfo>();
        [JsonProperty(PropertyName = "users")]
        public List<RocketChatUserInfo> Users { get { return _userLst; } set { _userLst = value; } }
    }

    public class RocketChatUserInfo {
        [JsonProperty(PropertyName = "_id")]
        public string UserId { get; set; }

        [JsonProperty(PropertyName = "username")]
        public string Username { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string Status { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string Name { get; set; }

    }
}