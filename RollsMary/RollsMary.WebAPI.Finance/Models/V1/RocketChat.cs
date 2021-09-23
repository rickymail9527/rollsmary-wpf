using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {


    public class AgentFollowChatLoginRt {
        [JsonProperty(PropertyName = "rowID")]
        public long pRowID { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }
    }

    public class AgentFollowChatLoginRp {
        [JsonProperty(PropertyName = "rocketChat")]
        public LoginChatRoomRp RocketChat { get; set; }
    }

    public class GetRocketChatUserListRt
    {
        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
    }

    public class GetRocketChatAgentListRt {
        [JsonProperty(PropertyName = "rowID")]
        public long pRowID { get; set; }
    }

    /* -------- C# <-> Go models -------- */
    public class LoginChatRoomRt {
        [JsonProperty(PropertyName = "userLogin")]
        public string userLogin { get; set; }

        [JsonProperty(PropertyName = "userExternalId")]
        public string userExternalId { get; set; }

        [JsonProperty(PropertyName = "userName")]
        public string userName { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string appsId { get; set; }

        [JsonProperty(PropertyName = "languageCd")]
        public string languageCd { get; set; }

        [JsonProperty(PropertyName = "chatUsers")]
        public string chatUsers { get; set; }

        [JsonProperty(PropertyName = "adAccount")]
        public string adAccount { get; set; }
    }

    public class LoginChatRoomRp : BaseReponseModel {
        [JsonProperty(PropertyName = "userId")]
        public string UserId { get; set; }

        [JsonProperty(PropertyName = "authToken")]
        public string AuthToken { get; set; }
    }

    public class GetChatUserListRt {
        [JsonProperty(PropertyName = "isIncludeCSManager")]
        public bool IsIncludeCSManager { get; set; }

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

}