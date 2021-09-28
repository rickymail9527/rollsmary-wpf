using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetProcessPokerPlayerQueueRt {

        [JsonProperty(PropertyName = "poker_tran_agent_roll_list")]
        public List<PokerTranAgentRollLstItem> PokerTranAgentRollLst { get; set; }

        [JsonProperty(PropertyName = "poker_agent_roll_list")]
        public List<PokerAgentRollLstItem> PokerAgentRollLst { get; set; }
    }

    public class PokerAgentRollLstItem {
        [JsonProperty(PropertyName = "poker_agent_roll_rid")]
        public long? PokerAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "auth_agent_code_in")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "curr_code")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "chip_code")]
        public string ChipCode { get; set; }

        [JsonProperty(PropertyName = "fx_rate")]
        public decimal? FxRate { get; set; }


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
        public List<AmtItemV2> ChipAmtLst { get; set; }

        [JsonProperty(PropertyName = "table_chip_amt")]
        public decimal? TableChipAmt { get; set; }

        [JsonProperty(PropertyName = "table_chip_amt_list")]
        public List<AmtItemV2> TableChipAmtLst { get; set; }

        [JsonProperty(PropertyName = "updated_by")]
        public long? UpdBy { get; set; }

        [JsonProperty(PropertyName = "updated_at")]
        public DateTime? UpdDT { get; set; }

        [JsonProperty(PropertyName = "comp_comm_rate")]
        public decimal? CompCommRate { get; set; }

        [JsonProperty(PropertyName = "agent_comm_rate")]
        public decimal? AgentCommRate { get; set; }

        [JsonProperty(PropertyName = "created_by")]
        public long? CrtBy { get; set; }

        [JsonProperty(PropertyName = "created_at")]
        public DateTime? CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "is_owner")]
        public Char? IsOwner { get; set; }
    }

    public class PokerTranAgentRollLstItem {

        [JsonProperty(PropertyName = "poker_tran_agent_roll_rid")]
        public long? PokerTranAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "poker_agent_roll_rid")]
        public long? PokerAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "poker_tran_rid")]
        public long? PokerTranRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "seat_id")]
        public int? SeatID { get; set; }

        [JsonProperty(PropertyName = "seat_type")]
        public string SeatType { get; set; }

        [JsonProperty(PropertyName = "join_state")]
        public char? RecStatus { get; set; }

        [JsonProperty(PropertyName = "in_time")]
        public DateTime? StartDT { get; set; }

        [JsonProperty(PropertyName = "out_time")]
        public DateTime? EndDT { get; set; }

        [JsonProperty(PropertyName = "updated_by")]
        public long? UpdBy { get; set; }

        [JsonProperty(PropertyName = "updated_at")]
        public DateTime? UpdDT { get; set; }
    }

    public class PokerAgentRollLstItemV2 {
        public long? PokerAgentRollRID { get; set; }
        public string AgentCodeIn { get; set; }
        public string AuthAgentCodeIn { get; set; }
        public string CurrCode { get; set; }
        public string ChipCode { get; set; }
        public decimal? FxRate { get; set; }
        public string SysRemark { get; set; }
        public string SMSRemark { get; set; }
        public DateTime? StartDT { get; set; }
        public DateTime? EndDT { get; set; }
        public string RecStage { get; set; }
        public decimal? ChipAmt { get; set; }
        public decimal? CapitalAmt { get; set; }
        public decimal? TableChipAmt { get; set; }
        public decimal? WinLossAmt { get; set; }
        public long? UpdBy { get; set; }
        public DateTime? UpdDT { get; set; }
        public decimal? CompCommRate { get; set; }
        public decimal? AgentCommRate { get; set; }
        public long? CrtBy { get; set; }
        public DateTime? CrtTimestamp { get; set; }
        public Char? IsOwner { get; set; }
    }
}
