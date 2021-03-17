using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentSMSByTelWithFilterRt : BaseRt {
 
        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public DateTime pFromDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime pToDate { get; set; }

        [JsonProperty(PropertyName = "top")]
        public int pTop { get; set; }

        [JsonProperty(PropertyName = "msgKeywords")]
        public List<string> pMsgKeywords { get; set; }

        [JsonProperty(PropertyName = "smsGrpFilterList")]
        public List<SMSGrpFilterListModel> pSMSGrpFilterList { get; set; }

        [JsonProperty(PropertyName = "compFilterList")]
        public List<CompanyFilterListModel> pCompanyFilterList { get; set; }

        public GetAgentSMSByTelWithFilterRt() {
            this.pFromDate = DateTime.MinValue;
            this.pToDate = DateTime.MaxValue;
            this.pMsgKeywords = new List<string>();
            this.pTop = 50;
        }
    }

    public class SMSGrpFilterListModel {
        [JsonProperty(PropertyName = "smsGrp")]
        public string smsGrp { get; set; }
    }

    public class CompanyFilterListModel {
        [JsonProperty(PropertyName = "compNo")]
        public int compNo { get; set; }
    }

    public class GetAgentSMSByTelWithFilterRp {
        private List<AgentSMSByTelWithFilterModel> _Lst = new List<AgentSMSByTelWithFilterModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentSMSByTelWithFilterModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentSMSByTelWithFilterModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "smsType")]
        public string wSMSType { get; set; }

        [JsonProperty(PropertyName = "smsTypeTitle")]
        public string wSMSTypeName { get; set; }

        [JsonProperty(PropertyName = "smsGrp")]
        public string wSMSGrp { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? wSendDateTime { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "messageId")]
        public long wMessageId { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "msg")]
        public string wMessage { get; set; }

        [JsonProperty(PropertyName = "compMsgCount")]
        public int wCompMsgCount { get; set; }

        [JsonProperty(PropertyName = "compUnreadMsgCount")]
        public int wUnreadMsgCount { get; set; }

    }

}