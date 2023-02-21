using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentBFExpenseSummaryRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        //[JsonProperty(PropertyName = "itemType")]
        //public string pItemType { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        //[JsonProperty(PropertyName = "expiryType")]
        //public string pExpiryType { get; set; }

        [JsonProperty(PropertyName = "pointsType")]
        public int pPointsType { get; set; }
		
		 [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

        //[JsonProperty(PropertyName = "expType")]
        //public string pExpType { get; set; }



    }

    public class GetAgentBFExpenseSummaryRp {

        private List<AgentBFExpenseSummaryModel> _BFExpLst = new List<AgentBFExpenseSummaryModel>();
        private List<AgentBFExpenseSummaryModel> _BFCardExpLst = new List<AgentBFExpenseSummaryModel>();

        [JsonProperty(PropertyName = "totExp")]
        public decimal? wTotalExp { get; set; }




        [JsonProperty(PropertyName = "totBFExp")]
        public decimal? wTotalBFExp { get; set; }


        [JsonProperty(PropertyName = "bfExpList")]
        public List<AgentBFExpenseSummaryModel> BFExpList { get { return _BFExpLst; } set { _BFExpLst = value; } }

        [JsonProperty(PropertyName = "totBFCardExp")]
        public decimal? wTotalBFCardExp { get; set; }


        [JsonProperty(PropertyName = "bfCardExpList")]
        public List<AgentBFExpenseSummaryModel> BFCardExpList { get { return _BFCardExpLst; } set { _BFCardExpLst = value; } }

    }


    public class AgentBFExpenseSummaryModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "compNo")]
		public int? wCompNo { get; set; }

		[JsonProperty(PropertyName = "compCName")]
		public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string wCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "cageCName")]
        public string wCageCName { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string wYearMth { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal wBal { get; set; }

        [JsonProperty(PropertyName = "expirePeriod")]
        public string wExpirePeriod { get; set; }

        [JsonProperty(PropertyName = "itemType")]
        public string wItemType { get; set; }

        [JsonProperty(PropertyName = "drinkGrp")]
        public int wDrinkGrp { get; set; }

        //[JsonProperty(PropertyName = "expiryType")]
        //public string wExpiryType { get; set; }

        [JsonProperty(PropertyName = "expType")]
        public string wExpType { get; set; }

    }

}