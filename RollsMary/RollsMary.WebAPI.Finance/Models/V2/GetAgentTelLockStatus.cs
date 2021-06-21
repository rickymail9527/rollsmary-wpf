using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentTelLockStatusRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }

    }

    public class GetAgentTelLockStatusRp {
        private List<LockStatusModel> _DataLst = new List<LockStatusModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<LockStatusModel> Lst { get { return _DataLst; } set { _DataLst = value; } }
    }


    public class LockStatusModel {

        [JsonProperty(PropertyName = "lockDT")]
        public DateTime StartDateTime { get; set; }

        [JsonProperty(PropertyName = "processType")]
        public string ProcessType { get; set; }

        [JsonProperty(PropertyName = "processID")]
        public string ProcessID { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string AppType { get; set; }
    }

}