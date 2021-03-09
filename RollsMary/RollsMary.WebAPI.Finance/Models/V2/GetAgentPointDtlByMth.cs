using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentPointDtlByMthRt : BaseRt {

		[JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "pointsType")]
        public int pPointsType { get; set; }
		
		 [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

    }

    public class GetAgentPointDtlByMthRp {
        private List<AgentPointDtlByMthModel> _DataLst = new List<AgentPointDtlByMthModel>();
       

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentPointDtlByMthModel> Lst { get { return _DataLst; } set { _DataLst = value; } }

    }


    public class AgentPointDtlByMthModel {

		[JsonProperty(PropertyName = "compNo")]
		public int? wCompNo { get; set; }

		[JsonProperty(PropertyName = "compCName")]
		public string wCompCName { get; set; }

		[JsonProperty(PropertyName = "agentCodeIn")]
		public string wAgentCodeIn { get; set; }

		[JsonProperty(PropertyName = "agentCode")]
		public string wAgentCode { get; set; }

		[JsonProperty(PropertyName = "agentCodeDisplay")]
		public string wAgentCode_Display { get; set; }

		[JsonProperty(PropertyName = "agentCName")]
		public string wAgentCName { get; set; }
		
        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

		[JsonProperty(PropertyName = "drinkAmt")]
		public decimal wDrinkAmt { get; set; }

		[JsonProperty(PropertyName = "rollAmt")]
		public decimal wRollAmt { get; set; }

		//[JsonProperty(PropertyName = "expAmt")]
		//public decimal wExpAmt { get; set; }

		//[JsonProperty(PropertyName = "drinkGrp")]
		//public int wDrinkGrp { get; set; }


		[JsonProperty(PropertyName = "yearMth")]
		public string wYearMth { get; set; }

	}

}