using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAccountActionHistWithFilterRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "actionStatus")]
        public string pActionStatus { get; set; }
        
        [JsonProperty(PropertyName = "fromDate")]
        public DateTime pFromDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime pToDate { get; set; }

        [JsonProperty(PropertyName = "top")]
        public int pTop { get; set; }

        [JsonProperty(PropertyName = "msgKeywords")]
        public List<string> pMsgKeywords { get; set; }

        public GetAccountActionHistWithFilterRt() {
            this.pFromDate = DateTime.MinValue;
            this.pToDate = DateTime.MaxValue;
            this.pMsgKeywords = new List<string>();
            this.pTop = 50;
        }
    }

    public class GetAccountActionHistWithFilterRp {
        private List<AccountActionHistListModel> _DataLst = new List<AccountActionHistListModel>();
        
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<AccountActionHistListModel> Lst { get { return _DataLst; } set { _DataLst = value; } }

    }


    public class AccountActionHistListModel {

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "actionStatus")]
        public char ActionStatus { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public string ActionType { get; set; }

        [JsonProperty(PropertyName = "remarks")]
        public string Remarks { get; set; }

    }

}