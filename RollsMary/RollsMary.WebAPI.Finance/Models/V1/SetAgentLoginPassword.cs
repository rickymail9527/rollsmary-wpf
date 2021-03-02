using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetAgentLoginPasswordRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public string pActionType { get; set; }

        [JsonProperty(PropertyName = "oldAppsPassword")]
        public string pOldAppsPassword { get; set; }

        [JsonProperty(PropertyName = "newAppsPassword")]
        public string pNewAppsPassword { get; set; }

        [JsonProperty(PropertyName = "requestId")]
        public long pRequestId { get; set; }
    }

    public class SetAgentLoginPasswordRp {
        private List<TelLoginModel> _Lst = new List<TelLoginModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<TelLoginModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }
}