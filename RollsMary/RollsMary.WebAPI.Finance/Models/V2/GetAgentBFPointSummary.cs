using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentBFPointSummaryRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        //[JsonProperty(PropertyName = "itemType")]
        //public string pItemType { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "expiryType")]
        public string pExpiryType { get; set; }

        [JsonProperty(PropertyName = "pointsType")]
        public int pPointsType { get; set; }
		
		 [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

        //[JsonProperty(PropertyName = "expType")]
        //public string pExpType { get; set; }



    }

    public class GetAgentBFPointSummaryRp {
        private List<AgentBFPointSummaryModel> _DataLst = new List<AgentBFPointSummaryModel>();

        [JsonProperty(PropertyName = "totExp")]
        public decimal? wTotalExp { get; set; }


        [JsonProperty(PropertyName = "dataList")]
        public List<AgentBFPointSummaryModel> Lst { get { return _DataLst; } set { _DataLst = value; } }
       
    }


    public class AgentBFPointSummaryModel {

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

        [JsonProperty(PropertyName = "expiryType")]
        public string wExpireType { get; set; }

        //[JsonProperty(PropertyName = "expType")]
        //public string wExpType { get; set; }

    }

}