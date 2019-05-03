using Newtonsoft.Json;
using System;

using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetPokerSettlementRt {
        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }


        [JsonProperty(PropertyName = "action_type")]
        public char ActionType { get; set; }

        [JsonProperty(PropertyName = "updby")]
        public long UpdBy { get; set; }

        [JsonProperty(PropertyName = "user_action_code")]
        public string ActionCode { get; set; }


        [JsonProperty(PropertyName = "agent_list")]
        public List<agent_list> AgentList { get; set; }


        [JsonProperty(PropertyName = "poker_ins_tran_list")]
        public List<poker_ins_tran_list> PokerInsTranList { get; set; }

        [JsonProperty(PropertyName = "poker_insurance_rowid")]
        public long PokerInsTranRID { get; set; }

        [JsonProperty(PropertyName = "capital_chip_amt")]
        public decimal CapitalChipAmt { get; set; }

        [JsonProperty(PropertyName = "balance_chip_amt")]
        public decimal BalChipAmt { get; set; }

        [JsonProperty(PropertyName = "win_loss_amt")]
        public decimal WinLossAmt { get; set; }

        [JsonProperty(PropertyName = "poker_ins_ratio_list")]
        public List<poker_ins_ratio_list> PokerInsRatioList { get; set; }
    }


    public class agent_list {

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "rec_stage")]
        public string RecStage { get; set; }

        //[JsonProperty(PropertyName = "capital_amt")]
        //public Decimal CapitalAmt { get; set; }

        //[JsonProperty(PropertyName = "chip_amt")]
        //public Decimal ChipAmt { get; set; }

        [JsonProperty(PropertyName = "table_chip_amt")]
        public decimal TableChipAmt { get; set; }

        //[JsonProperty(PropertyName = "win_loss_amt")]
        //public Decimal WinLossAmt { get; set; }
    }

    public class poker_ins_tran_list {

        [JsonProperty(PropertyName = "poker_insurance_rowid")]
        public long PokerInsTranRID { get; set; }

        [JsonProperty(PropertyName = "capital_chip_amt")]
        public Decimal CapitalChipAmt { get; set; }

        [JsonProperty(PropertyName = "balance_chip_amt")]
        public Decimal BalChipAmt { get; set; }

        [JsonProperty(PropertyName = "win_loss_amt")]
        public Decimal WinLossAmt { get; set; }

    }

    public class poker_ins_ratio_list {

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public Decimal Ratio { get; set; }

        [JsonProperty(PropertyName = "record_state")]
        public string Recordstate { get; set; }
    }

}
