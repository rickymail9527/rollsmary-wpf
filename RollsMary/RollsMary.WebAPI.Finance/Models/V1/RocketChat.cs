using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {

    public class AgentLoginChatRoomRt {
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
        public string agentDefaultChatUsers { get; set; }
    }

    public class LoginChatRoomRp : BaseReponseModel {
        [JsonProperty(PropertyName = "userId")]
        public string UserId { get; set; }

        [JsonProperty(PropertyName = "authToken")]
        public string AuthToken { get; set; }
    }

    public class AgentFollowLoginChatRoomRt {

        [JsonProperty(PropertyName = "agentFollowLogin")]
        public string agentFollowLogin { get; set; }

        [JsonProperty(PropertyName = "agentFollowExternalId")]
        public string agentFollowExternalId { get; set; }

        [JsonProperty(PropertyName = "agentFollowName")]
        public string agentFollowName { get; set; }

        [JsonProperty(PropertyName = "agentUsers")]
        public string agentUsers { get; set; }
    }

    public class GetRocketChatUserListRt {
        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
    }

    public class GetRocketChatAgentListRt {
        [JsonProperty(PropertyName = "rowID")]
        public long pRowID { get; set; }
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
        public string _Id { get; set; }

        [JsonProperty(PropertyName = "username")]
        public string Username { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string Status { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string Name { get; set; }

    }

    public class AgentFollowChatLoginRt {
        [JsonProperty(PropertyName = "rowID")]
        public long pRowID { get; set; }
    }

    public class AgentFollowChatLoginRp {
        [JsonProperty(PropertyName = "rocketChat")]
        public LoginChatRoomRp rocketChat { get; set; }
    }
}