using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentAuthTelStatusListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetAgentAuthTelStatusListRp {
        private List<AgentAuthTelStatusListModel> _DataLst = new List<AgentAuthTelStatusListModel>();

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agentNickName")]
        public string wNickName { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentAuthTelStatusListModel> Lst { get { return _DataLst; } set { _DataLst = value; } }

    }


    public class AgentAuthTelStatusListModel {

        [JsonProperty(PropertyName = "smsTelRid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "customerRid")]
        public System.Nullable<long> wCustomerRid { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "userLineGrp")]
        public string wUserLineGrp { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string wDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "smsGrp")]
        public string wSMSGrp { get; set; }

        [JsonProperty(PropertyName = "seq")]
        private int wSeq { get; set; }

        [JsonProperty(PropertyName = "manageLvlAgentCodeIn")]
        private string wManageLvlAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "countryCode")]
        private string wCountryCode { get; set; }

        [JsonProperty(PropertyName = "sunBinding")]
        private System.Nullable<char> wSunBinding { get; set; }

        [JsonProperty(PropertyName = "isActive")]
        public string IsActive { get; set; }

    }

}