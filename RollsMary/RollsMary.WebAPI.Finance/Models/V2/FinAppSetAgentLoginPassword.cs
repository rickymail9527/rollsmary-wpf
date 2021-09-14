using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class FinAppSetAgentLoginPasswordRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public string pActionType { get; set; }

        [JsonProperty(PropertyName = "oldAppsPassword")]
        public string pOldAppsPassword { get; set; }

        [JsonProperty(PropertyName = "newAppsPassword")]
        public string pNewAppsPassword { get; set; }

        [JsonProperty(PropertyName = "requestId")]
        public long pRequestId { get; set; }

        [JsonProperty(PropertyName = "serectStr")]
        public string pSerectStr { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }
    }
    public class FinAppSetAgentLoginPasswordRp {
        private List<FinAppTelLoginModel> _Lst = new List<FinAppTelLoginModel>();
        [JsonProperty(PropertyName = "dataList")]
        public List<FinAppTelLoginModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }
}