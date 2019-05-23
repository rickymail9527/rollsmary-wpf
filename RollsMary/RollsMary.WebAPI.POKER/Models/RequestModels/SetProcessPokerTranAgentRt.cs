using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetProcessPokerTranAgentRt {

        [JsonProperty(PropertyName = "poker_tran_rid")]
        public long? PokerTranRID { get; set; }

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "table_rid")]
        public long? TableRID { get; set; }

        [JsonProperty(PropertyName = "poker_tran_agent_rid")]
        public long? PokerTranAgentRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "auth_agent_code_in")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "sys_remark")]
        public string SysRemark { get; set; }

        [JsonProperty(PropertyName = "sms_remark")]
        public string SMSRemark { get; set; }

        [JsonProperty(PropertyName = "in_time")]
        public DateTime? StartDT { get; set; }

        [JsonProperty(PropertyName = "out_time")]
        public DateTime? EndDT { get; set; }

        [JsonProperty(PropertyName = "join_state")]
        public string RecStage { get; set; }

        [JsonProperty(PropertyName = "capital_amt")]
        public decimal? CapitalAmt { get; set; }

        [JsonProperty(PropertyName = "chip_amt")]
        public decimal? ChipAmt { get; set; }

        [JsonProperty(PropertyName = "chip_amt_list")]
        public List<AmtItem> ChipAmtLst { get; set; }

        [JsonProperty(PropertyName = "table_chip_amt")]
        public decimal? TableChipAmt { get; set; }

        [JsonProperty(PropertyName = "table_chip_amt_list")]
        public List<AmtItem> TableChipAmtLst { get; set; }

        [JsonProperty(PropertyName = "win_loss_amt")]
        public decimal? WinLossAmt { get; set; }

        [JsonProperty(PropertyName = "ishost")]
        public char? IsOwner { get; set; }

        [JsonProperty(PropertyName = "updated_by")]
        public long? UpdBy { get; set; }

        [JsonProperty(PropertyName = "updated_at")]
        public DateTime? UpdDT { get; set; }
    }

    public class SetProcessPokerTranAgentItem {
        public long? PokerTranAgentRID { get; set; }
        public string AgentCodeIn { get; set; }
        public string AuthAgentCodeIn { get; set; }
        public string SysRemark { get; set; }
        public string SMSRemark { get; set; }
        public DateTime? StartDT { get; set; }
        public DateTime? EndDT { get; set; }
        public string RecStage { get; set; }
        public decimal? CapitalAmt { get; set; }
        public decimal? ChipAmt { get; set; }
        public decimal? TableChipAmt { get; set; }
        public decimal? WinLossAmt { get; set; }
        public char? IsOwner { get; set; }
        public long? UpdBy { get; set; }
        public DateTime? UpdDT { get; set; }
    }
}
