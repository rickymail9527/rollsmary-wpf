using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentCreditRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

    }

    public class GetSubAgentCreditRp {
        private List<SubAgentCreditModel> _Lst = new List<SubAgentCreditModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SubAgentCreditModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class SubAgentCreditModel {

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "currCodeTT")]
        public string currency_code_TT { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string currency_code { get; set; }

        [JsonProperty(PropertyName = "credit")]
        public decimal credit { get; set; }

        [JsonProperty(PropertyName = "creditOperate")]
        public decimal credit_operate { get; set; }

        [JsonProperty(PropertyName = "creditForeign")]
        public decimal credit_foreign { get; set; }

        [JsonProperty(PropertyName = "creditCapital")]
        public decimal credit_capital { get; set; }

        [JsonProperty(PropertyName = "monthInterest")]
        public decimal month_interest { get; set; }

        [JsonProperty(PropertyName = "marker")]
        public decimal marker { get; set; }

        [JsonProperty(PropertyName = "creditBal")]
        public decimal credit_balace { get; set; }



    }

}