using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentExpenseDetailRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

        [JsonProperty(PropertyName = "expType")]
        public string pExpType { get; set; }

        public GetAgentExpenseDetailRt() {
            this.pExpType = string.Empty;
        }

    }

    public class GetAgentExpenseDetailRp {
        private List<AgentExpenseDetailModel> _ExpLst = new List<AgentExpenseDetailModel>();
        private List<AgentExpenseDetailModel> _CardExpList = new List<AgentExpenseDetailModel>();

        [JsonProperty(PropertyName = "totAmt")]
        public decimal? wTotalAmt { get; set; }

        [JsonProperty(PropertyName = "totExpAmt")]
        public decimal? wTotalExpAmt { get; set; }

        [JsonProperty(PropertyName = "expList")]
        public List<AgentExpenseDetailModel> expList { get { return _ExpLst; } set { _ExpLst = value; } }

        [JsonProperty(PropertyName = "totCardExpAmt")]
        public decimal? wTotalCardExpAmt { get; set; }

        [JsonProperty(PropertyName = "cardExpList")]
        public List<AgentExpenseDetailModel> cardExpList { get { return _CardExpList; } set { _CardExpList = value; } }

    }


    public class AgentExpenseDetailModel {

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? wCurDateTime { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string wCustName { get; set; }

        [JsonProperty(PropertyName = "expType")]
        public string wExpType { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int? wCompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }
      
        [JsonProperty(PropertyName = "voucherNo")]
        public string wVoucherNo { get; set; }
   
        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal wAmount { get; set; }

        [JsonProperty(PropertyName = "expTypeCode")]
        public string wExpTypeCode { get; set; }

        [JsonProperty(PropertyName = "expTypeDesc")]
        public string wExpTypeDesc { get; set; }

        [JsonProperty(PropertyName = "shopName")]
        public string wShopName { get; set; }
     
        [JsonProperty(PropertyName = "bonusPointType")]
        public int wBonusPtType { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string wCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "cageCName")]
        public string wCageCName { get; set; }

    }

}