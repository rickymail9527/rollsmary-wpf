using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerInsTranEditRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "poker_insurance_rowid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "seq_no")]
        public int SeqNo { get; set; }

        [JsonProperty(PropertyName = "capital_chip_amt")]
        public decimal? CapitalChipAmt { get; set; }

        [JsonProperty(PropertyName = "sys_bal_chip_amt")]
        public decimal? SysBalChipAmt { get; set; }

        [JsonProperty(PropertyName = "balance_chip_amt")]
        public decimal? BalChipAmt { get; set; }

        [JsonProperty(PropertyName = "win_loss_amt")]
        public decimal? WinLossAmt { get; set; }

        [JsonProperty(PropertyName = "started_at")]
        public DateTime? StartDT { get; set; }

        [JsonProperty(PropertyName = "ended_at")]
        public DateTime? EndDT { get; set; }

        [JsonProperty(PropertyName = "insurance_status")]
        public char RecStatus { get; set; }

        [JsonProperty(PropertyName = "updated_cname")]
        public string UpdByCName { get; set; }

        [JsonProperty(PropertyName = "upd_dt")]
        public DateTime? UpdDT { get; set; }

        [JsonProperty(PropertyName = "insurance_ratio_list")]
        public List<InsuranceRatioItem> InsuranceRatioList { get; set; }

    }

    public class InsuranceRatioItem {
        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_code_display")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agent_cname")]
        public string Agent_CName { get; set; }

        [JsonProperty(PropertyName = "agent_nickname")]
        public string Agent_NickName { get; set; }

        [JsonProperty(PropertyName = "poker_nick_name")]
        public string PokerNickName { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal? Ratio { get; set; }
    }




}
