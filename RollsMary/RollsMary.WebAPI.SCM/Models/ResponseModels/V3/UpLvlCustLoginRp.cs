using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class UpLvlCustLoginRp {
        [JsonProperty(PropertyName = "customerRid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string TelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustCName { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string TelbCurrCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string AgentID { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentName { get; set; }

        [JsonProperty(PropertyName = "totCustCnt")]
        public int TotTelbCustCnt { get; set; }

        private List<MemberDataLstDataModel> _MemberDataLst = new List<MemberDataLstDataModel>();
        [JsonProperty(PropertyName = "memberDataList")]
        public List<MemberDataLstDataModel> MemberDataLst { get { return _MemberDataLst; } set { _MemberDataLst = value; } }

    }
}
