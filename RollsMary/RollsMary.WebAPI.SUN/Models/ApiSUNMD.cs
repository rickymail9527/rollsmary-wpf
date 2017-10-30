using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models {
    #region Request Models 
    public class GetAgentFollowListRt {
        [JsonProperty(PropertyName = "userId")]
        public string pUserID { get; set; }

    }

    public class CheckAccessRightByUserRt {
        [JsonProperty(PropertyName = "userId")]
        public string pUserID { get; set; }

        [JsonProperty(PropertyName = "checkList")]
        public List<AccessRightByUserRtDataModel> pCheckAgentList { get; set; }

    }
    #endregion

    #region Response Models
    public class GetAgentFollowListRp : SUNMDApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public List<AgentFollowListDataModel> wLst { get; set; }
    }

    public class CheckAccessRightByUserRp : SUNMDApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public AccessRightByUserRpDataModel wResult { get; set; }
    }
    #endregion

    #region Data Models
    public class SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "wMsgNo")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "wSuccess")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "wMsg")]
        public string wMessage { get; set; }
    }

    public class AgentFollowListDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }
    }

    public class AccessRightByUserRtDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }
    }

    public class AccessRightByUserRpDataModel {
        [JsonProperty(PropertyName = "accessList")]
        public List<AccessRightByUserRtDataModel> wAccessList { get; set; }

        [JsonProperty(PropertyName = "denyList")]
        public List<AccessRightByUserRtDataModel> wdenyList { get; set; }
    }
    #endregion

}

