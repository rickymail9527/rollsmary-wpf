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

        [JsonProperty(PropertyName = "new_table_rid")]
        public long? NewTableRID { get; set; }

        [JsonProperty(PropertyName = "seat_id")]
        public int? SeatID { get; set; }

        [JsonProperty(PropertyName = "seat_type")]
        public string SeatType { get; set; }

        [JsonProperty(PropertyName = "poker_tran_agent_roll_rid")]
        public long? PokerTranAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "poker_agent_roll_rid")]
        public long? PokerAgentRollRID { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "auth_agent_code_in")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cage_code_in")]
        public string CageCodeIn { get; set; }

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

        [JsonProperty(PropertyName = "chip_amt")]
        public decimal? ChipAmt { get; set; }

        [JsonProperty(PropertyName = "play_type")]
        public string PlayType { get; set; }

        [JsonProperty(PropertyName = "cust_type")]
        public string CustType { get; set; }

        [JsonProperty(PropertyName = "cust_rid")]
        public long CustRid { get; set; }

        [JsonProperty(PropertyName = "cust_cname")]
        public string CustCName { get; set; }

        [JsonProperty(PropertyName = "cust_nick_name")]
        public string CustNickName { get; set; }

        [JsonProperty(PropertyName = "cust_id_type")]
        public string CustIDType { get; set; }

        [JsonProperty(PropertyName = "cust_id_no")]
        public string CustIDNo { get; set; }

        [JsonProperty(PropertyName = "cust_remark")]
        public string CustRemark { get; set; }

        [JsonProperty(PropertyName = "sms_stage")]
        public string SMSStage { get; set; }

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

        [JsonProperty(PropertyName = "contact_list")]
        public List<ContactItem> ContactLst { get; set; }
    }

    public class SetProcessPokerTranAgentItem {
        public long? PokerTranAgentRollRID { get; set; }
        public long? PokerAgentRollRID { get; set; }
        public int? SeatID { get; set; }
        public string SeatType { get; set; }
        public string AgentCodeIn { get; set; }
        public string AuthAgentCodeIn { get; set; }
        public string PokerTranAgentRollStatus { get; set; }
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public string SysRemark { get; set; }
        public string SMSRemark { get; set; }
        public DateTime? StartDT { get; set; }
        public DateTime? EndDT { get; set; }
        public string RecStage { get; set; }
        public decimal? ChipAmt { get; set; }
        public decimal? TableChipAmt { get; set; }
        public decimal? WinLossAmt { get; set; }
        public decimal? ReqNoCommAmt { get; set; }
        public long? UpdBy { get; set; }
        public DateTime? UpdDT { get; set; }
        public string PlayType { get; set; }
        public string CustType { get; set; }
        public long CustRid { get; set; }
        public string CustCName { get; set; }
        public string CustNickName { get; set; }
        public string CustIDType { get; set; }
        public string CustIDNo { get; set; }
        public string CustRemark { get; set; }
        public string SMSStage { get; set; }



    }

    public class AmtItemV2 {

        [JsonProperty(PropertyName = "poker_agent_roll_capital_rid")]
        public long? PokerAgentRollCapitalRID { get; set; }

        [JsonProperty(PropertyName = "seq_no")]
        public int? SeqNo { get; set; }

        [JsonProperty(PropertyName = "created_at")]
        public DateTime? CrtDate { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public Decimal? Amount { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "leave_action")]
        public string LeaveAction { get; set; }

        [JsonProperty(PropertyName = "void_by")]
        public long? VoidBy { get; set; }

        [JsonProperty(PropertyName = "void_at")]
        public DateTime? VoidDT { get; set; }

        [JsonProperty(PropertyName = "record_state")]
        public string RecordState { get; set; }

    }

    public class ContactItem {

        [JsonProperty(PropertyName = "cust_rid")]
        public long? CustRID { get; set; }

        [JsonProperty(PropertyName = "ext_type")]
        public string ExtType { get; set; }

        [JsonProperty(PropertyName = "ext_value")]
        public string ExtValue { get; set; }

        [JsonProperty(PropertyName = "void_by")]
        public long? VoidBy { get; set; }

        [JsonProperty(PropertyName = "void_at")]
        public DateTime? VoidDT { get; set; }
    }
}
