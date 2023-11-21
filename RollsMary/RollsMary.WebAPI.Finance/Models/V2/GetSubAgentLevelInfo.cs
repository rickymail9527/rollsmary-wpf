using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetSubAgentLevelInfoRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

    }

    public class GetSubAgentLevelInfoRp {
        private List<SubAgentLevelInfoModel> _Lst = new List<SubAgentLevelInfoModel>();

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "agentLevel")]
        public int wAgentLevel { get; set; }

        [JsonProperty(PropertyName = "level")]
        public int wLevel { get; set; }

        [JsonProperty(PropertyName = "directDownLine")]
        public int wDirectDownLine { get; set; }

        [JsonProperty(PropertyName = "toDownLine")]
        public int wTotalDownLine { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<SubAgentLevelInfoModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class SubAgentLevelInfoModel {

        [JsonProperty(PropertyName = "agentCodeUp")]
        public string wAgentCode_Up { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplayUp")]
        public string wAgentCode_Display_Up { get; set; }

        [JsonProperty(PropertyName = "agentCodeInUp")]
        public string wAgentCodeIn_Up { get; set; }

        [JsonProperty(PropertyName = "agentCNameUp")]
        public string wAgentCName_Up { get; set; }

        [JsonProperty(PropertyName = "agentLevelUp")]
        public int wAgentLevel_Up { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "agentLevel")]
        public int wAgentLevel { get; set; }

        [JsonProperty(PropertyName = "level")]
        public int wLevel { get; set; }

        [JsonProperty(PropertyName = "directDownLine")]
        public int wDirectDownLine { get; set; }

        [JsonProperty(PropertyName = "toDownLine")]
        public int wTotalDownLine { get; set; }

        [JsonProperty(PropertyName = "agentSignupDatetime")]
        public DateTime? wCreateDate { get; set; }

    }

}