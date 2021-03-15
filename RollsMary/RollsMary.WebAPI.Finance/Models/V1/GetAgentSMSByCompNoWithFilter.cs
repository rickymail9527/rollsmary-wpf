using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentSMSByCompNoWithFilterRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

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

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "pageNum")]
        public int pPageNum { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }

        [JsonProperty(PropertyName = "msgKeywords")]
        public List<string> pMsgKeywords { get; set; }

        [JsonProperty(PropertyName = "smsGrpFilterList")]
        public List<AgentSMSByCompNoSMSGrpFilterListModel> pSMSGrpFilterList { get; set; }

        public GetAgentSMSByCompNoWithFilterRt() {
            this.pPageNum = 1;
            this.pPageSize = 50;
            this.pFromDate = DateTime.MinValue;
            this.pToDate = DateTime.MaxValue;
        }
    }

    public class AgentSMSByCompNoSMSGrpFilterListModel {
        [JsonProperty(PropertyName = "smsGrp")]
        public string smsGrp { get; set; }
    }




    public class GetAgentSMSByCompNoWithFilterRp {
        private List<AgentSMSByCompNoModel> _Lst = new List<AgentSMSByCompNoModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentSMSByCompNoModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AgentSMSByCompNoModel {
       
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "msg")]
        public string wMessage { get; set; }

        [JsonProperty(PropertyName = "messageId")]
        public string wMessageID { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? wSendDateTime { get; set; }

        [JsonProperty(PropertyName = "smsType")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "smsTypeTitle")]
        public string wDesc { get; set; }

        [JsonProperty(PropertyName = "isReaded")]
        public Char IsReaded { get; set; }
    }
}