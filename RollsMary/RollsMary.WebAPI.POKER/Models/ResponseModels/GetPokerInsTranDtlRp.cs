using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {

    public class GetPokerInsTranDtlRp : ResponseBaseModel {

        [JsonProperty(PropertyName = "poker_ins_tran_dtl_rid")]
        public long? PokerInsTranDtlRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_code_display")]
        public string AgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "agent_cname")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "agent_nick_name")]
        public string AgentNickName { get; set; }

        [JsonProperty(PropertyName = "poker_nick_name")]
        public string PokerNickName { get; set; }

        [JsonProperty(PropertyName = "insurance_amt")]
        public decimal? InsuranceAmt { get; set; }

        [JsonProperty(PropertyName = "outs")]
        public int? Outs { get; set; }

        [JsonProperty(PropertyName = "insurance_rate")]
        public decimal? InsuranceRate { get; set; }

        [JsonProperty(PropertyName = "insurance_ratio_list")]
        public List<InsuranceRatioItem> InsuranceRatioList { get; set; }
    }
}
