using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentCommissionRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dnAgentCodeIn")]
        public string pDnAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearmth { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int? pCompNo { get; set; }

        [JsonProperty(PropertyName = "selectType")]
        public string pSelectType { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "locationGrp")]
        public string pLocationGrp { get; set; }

    }

    public class GetSubAgentCommissionRp {
        private List<SubAgentCommissionDtlModel> _Lst = new List<SubAgentCommissionDtlModel>();

        [JsonProperty(PropertyName = "totDrinkShare")]
        public decimal? wTotDrinkShare { get; set; }

        [JsonProperty(PropertyName = "totDrinkNonShare")]
        public decimal? wTotDrinkNonShare { get; set; }


        [JsonProperty(PropertyName = "dataList")]
        public List<SubAgentCommissionDtlModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class SubAgentCommissionDtlModel {

        [JsonProperty(PropertyName = "agentCName")]
        public string agent_name { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string agent_code { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string agent_code_display { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string agent_codein { get; set; }

        [JsonProperty(PropertyName = "compNoTT")]
        public string company_no_TT { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int company_no { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string company_name { get; set; }

        [JsonProperty(PropertyName = "currCodeTT")]
        public string currency_code_TT { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string currency_code { get; set; }

        [JsonProperty(PropertyName = "rollingAmt")]
        public decimal rolling_amount { get; set; }

        [JsonProperty(PropertyName = "commAmt")]
        public decimal commission_amount { get; set; }

        [JsonProperty(PropertyName = "drinkShare")]
        public decimal drink_share { get; set; }

        [JsonProperty(PropertyName = "drinkNonShare")]
        public decimal drink_wynn { get; set; }


    }

}