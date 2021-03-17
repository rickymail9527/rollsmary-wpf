using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentInHouseSummaryRt : BaseRt {
        [JsonProperty(PropertyName = "date")]
        public DateTime? pCrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string pCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

        public GetAgentInHouseSummaryRt()
        {
            this.pCompNo = 0;
            this.pCageCodeIn = "";
        }
    }


    public class GetAgentInHouseSummaryRp {
        private List<RollingCageTotalLstModel> _RollCageTotLstInHKD = new List<RollingCageTotalLstModel>();
        private List<RollingCageTotalLstModel> _RollCageTotLst = new List<RollingCageTotalLstModel>();
        private List<AgentSummaryPlaceModel> _AgentSumPlace = new List<AgentSummaryPlaceModel>();

        [JsonProperty(PropertyName = "customerIn")]
        public int? wCustomer_In { get; set; }

        [JsonProperty(PropertyName = "customerOut")]
        public int? wCustomer_Out { get; set; }

        [JsonProperty(PropertyName = "customerTot")]
        public int? wCustomer_Total { get; set; }

        [JsonProperty(PropertyName = "rollingCageTotLstInHKD")]
        public List<RollingCageTotalLstModel> RollCageTotLstInHKD { get { return _RollCageTotLstInHKD; } set { _RollCageTotLstInHKD = value; } }

        [JsonProperty(PropertyName = "rollingCageTotLst")]
        public List<RollingCageTotalLstModel> RollCageTotLst { get { return _RollCageTotLst; } set { _RollCageTotLst = value; } }

        [JsonProperty(PropertyName = "agentSummaryPlace")]
        public List<AgentSummaryPlaceModel> AgentSumPlace { get { return _AgentSumPlace; } set { _AgentSumPlace = value; } }
    }

    public class RollingCageTotalLstModel {
        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "rollingAmt")]
        public decimal wRoll { get; set; }

        [JsonProperty(PropertyName = "rollingAmtA")]
        public decimal wRollA { get; set; }

        [JsonProperty(PropertyName = "rollingAmtB")]
        public decimal wRollB { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }
    }

    public class AgentSummaryPlaceModel {

        private List<CustWinLossRemarkLstModel> _CapitalRemarkLst = new List<CustWinLossRemarkLstModel>();

        [JsonProperty(PropertyName = "compNo")]
        public int? wCompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string wCustCName { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "currCName")]
        public string wCurrCName { get; set; }

        [JsonProperty(PropertyName = "rollingAmt")]
        public decimal wRoll { get; set; }

        [JsonProperty(PropertyName = "rollingAmtA")]
        public decimal wRollA { get; set; }

        [JsonProperty(PropertyName = "rollingAmtB")]
        public decimal wRollB { get; set; }

        [JsonProperty(PropertyName = "winLoss")]
        public decimal wWinLoss { get; set; }

        [JsonProperty(PropertyName = "checkInDateTime")]
        public DateTime? wInDateTime { get; set; }

        [JsonProperty(PropertyName = "checkOutDateTime")]
        public DateTime? wOutDateTime { get; set; }

        [JsonProperty(PropertyName = "isBPlay")]
        public string wIsBPlay { get; set; }

        [JsonProperty(PropertyName = "isTelebet")]
        public string wIsTelebet { get; set; }

        [JsonProperty(PropertyName = "isOperate")]
        public string wIsOperate { get; set; }

        [JsonProperty(PropertyName = "cusCount")]
        public int wCustomerCount { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string wCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "cageCName")]
        public string wCageCName { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "capitalRemarkLst")]
        public List<CustWinLossRemarkLstModel> CapitalRemarkLst { get { return _CapitalRemarkLst; } set { _CapitalRemarkLst = value; } }
    }

    public class CustWinLossRemarkLstModel {
        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? wDatetime { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }
    }
}