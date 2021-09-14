using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class AgentChatLoginRt : BaseRt {
        [JsonIgnore]
        public string pToken { get; set; }
    }

    public class AgentChatLoginRp {
        [JsonProperty(PropertyName = "rocketChat")]
        public LoginChatRoomRp RocketChat { get; set; }
    }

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

    public class AgentGetChatUserListRt : BaseRt {
        [JsonIgnore]
        public string pToken { get; set; }
    }

    public class AgentFollowGetChatUserListRt {
        [JsonProperty(PropertyName = "rowID")]
        public long pRowID { get; set; }
    }

    public class AgentFollowGetTeamChatUserListRt {
        [JsonProperty(PropertyName = "rowID")]
        public long pRowID { get; set; }
    }

    public class AgentFollowGetChatUserInfoRt {
        [JsonProperty(PropertyName = "username")]
        public string pUsername { get; set; }
    }

    public class AgentFollowGetChatUserInfoRp {
        private List<ChatUserInfoModel> _DataLst = new List<ChatUserInfoModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<ChatUserInfoModel> Lst { get { return _DataLst; } set { _DataLst = value; } }

        [JsonProperty(PropertyName = "agentCName")]
        public string CName { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
    }

    public class ChatUserInfoModel {

        [JsonProperty(PropertyName = "agentCName")]
        public string CName { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }
    }

    public class AgentFollowGetSelfInfoRt {
        [JsonProperty(PropertyName = "rowID")]
        public long pRowID { get; set; }
    }

    public class AgentFollowGetSelfInfoRp {
        [JsonProperty(PropertyName = "username")]
        public string Username { get; set; }

        [JsonProperty(PropertyName = "agentFollowCName")]
        public string CName { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
    }

    /* -------- C# <-> Go models -------- */
    public class LoginChatRoomRt {

        [JsonProperty(PropertyName = "type")]
        public string type { get; set; }

        [JsonProperty(PropertyName = "countryDialingCd")]
        public string countryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string phoneNo { get; set; }

        [JsonProperty(PropertyName = "userExternalId")]
        public string userExternalId { get; set; }

        [JsonProperty(PropertyName = "userLogin")]
        public string userLogin { get; set; }

        [JsonProperty(PropertyName = "userCode")]
        public string userCode { get; set; }

        [JsonProperty(PropertyName = "userName")]
        public string userName { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string appsId { get; set; }

        [JsonProperty(PropertyName = "globalAppsId")]
        public string globalAppsId { get; set; }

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
        [JsonProperty(PropertyName = "isIncludeCSManagers")]
        public bool IsIncludeCSManagers { get; set; }

        [JsonProperty(PropertyName = "agentFollows")]
        public string AgentFollows { get; set; }

        [JsonProperty(PropertyName = "agentAuths")]
        public string AgentAuths { get; set; }
    }

    public class GetRocketChatUserListRp : BaseReponseModel {
        private List<RocketChatUserInfo> _agentLst = new List<RocketChatUserInfo>();
        private List<RocketChatUserInfo> _csManagerLst = new List<RocketChatUserInfo>();
        private List<RocketChatUserInfo> _clubManagerLst = new List<RocketChatUserInfo>();

        [JsonProperty(PropertyName = "agents")]
        public List<RocketChatUserInfo> Agents { get { return _agentLst; } set { _agentLst = value; } }

        [JsonProperty(PropertyName = "csManagers")]
        public List<RocketChatUserInfo> CsManagers { get { return _csManagerLst; } set { _csManagerLst = value; } }

        [JsonProperty(PropertyName = "clubManagers")]
        public List<RocketChatUserInfo> ClubManagers { get { return _clubManagerLst; } set { _clubManagerLst = value; } }

        [JsonProperty(PropertyName = "agentFollows")]
        public Dictionary<string, List<RocketChatUserInfo>> AgentFollows { get; set; }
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

        [JsonProperty(PropertyName = "agentLogin")]
        public string AgentLogin { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "agentEName")]
        public string AgentEName { get; set; }

        [JsonProperty(PropertyName = "agentCodeOld")]
        public string AgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "agentCodeSrc")]
        public string AgentCode_Src { get; set; }

        [JsonProperty(PropertyName = "userRid")]
        public long UserRid { get; set; }


        [JsonIgnore]
        public Dictionary<string, string> CustomFields { get; set; }
    }

    public class GetRocketChatUserInfoRt {
        [JsonProperty(PropertyName = "username")]
        public string Username { get; set; }
    }

    public class UpdateRocketChatUserInfoRt {
        [JsonProperty(PropertyName = "userExternalId")]
        public long userExternalId { get; set; }

        [JsonProperty(PropertyName = "deptCode")]
        public string deptCode { get; set; }
    }

    public class GetRocketChatUserInfoRp : BaseReponseModel {
        [JsonProperty(PropertyName = "countryDialingCd")]
        public string CountryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string PhoneNo { get; set; }

        [JsonProperty(PropertyName = "userName")]
        public string UserName { get; set; }

        [JsonProperty(PropertyName = "username")]
        public string Username { get; set; }
    }

    public class AgentLogoutChatRt {
        [JsonProperty(PropertyName = "countryDialingCd")]
        public string CountryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string PhoneNo { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string AppType { get; set; }
    }

    public class AgentLogoutChatRp : BaseReponseModel {

    }

}