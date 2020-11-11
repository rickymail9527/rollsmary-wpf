using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentLatestListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "showType")]
        public string pShowType { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string pAgentCName { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

    }

    public class GetSubAgentLatestListRp {
        private List<SubAgentLatestListModel> _Lst = new List<SubAgentLatestListModel>();

        [JsonProperty(PropertyName = "agentCodeInUp")]
        public string wAgentCodeIn_up { get; set; }

        [JsonProperty(PropertyName = "agentCodeUp")]
        public string wAgentCode_up { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplayUp")]
        public string wAgentCode_Display_up { get; set; }

        [JsonProperty(PropertyName = "agentCNameUp")]
        public string wAgentCName_up { get; set; }

        [JsonProperty(PropertyName = "agentLvUp")]
        public int? wAgentLevel_up { get; set; }


        [JsonProperty(PropertyName = "dataList")]
        public List<SubAgentLatestListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class SubAgentLatestListModel {

        [JsonProperty(PropertyName = "upLvlAgentCode")]
        public string wUpLvlAgentCode { get; set; }

        [JsonProperty(PropertyName = "upLvlAgentCodeDisplay")]
        public string wUpLvlAgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "upLvlAgentCodeIn")]
        public string wUpLvlAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "upLvlAgentCName")]
        public string wUpLvlAgentCName { get; set; }

        [JsonProperty(PropertyName = "upLvlAgentLevel")]
        public int? wUpLvlAgentLevel { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentLevel")]
        public int? wAgentLevel { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "currCodeTT")]
        public string wCurrCode_TT { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal wAmount { get; set; }

        [JsonProperty(PropertyName = "latestTranDateTime")]
        public DateTime? wLatest_Tran_DateTime { get; set; }


    }

}