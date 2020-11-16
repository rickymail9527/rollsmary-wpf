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