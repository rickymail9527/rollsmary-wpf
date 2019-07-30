using System;
using System.Collections.Generic;

namespace RollsMary.Data.RequestModels.Poker {

    public class SetProcessPokerTranAgentRt : BaseListRt {
        public long? PokerTranRID { get; set; }
        public string PokaiAppRID { get; set; }
        public long? pTableRID { get; set; }
        public string pRecStage { get; set; }
        public List<SetProcessPokerTranAgentItem> pAgentList { get; set; }
        public List<AmtItem> pChipAmtList { get; set; }
        public List<AmtItem> pTableChipAmtList { get; set; }
    }

    public class SetProcessPokerTranAgentItem {
        public long? PokerTranAgentRollRID { get; set; }
        public long? PokerAgentRollRID { get; set; }
        public string AgentCodeIn { get; set; }
        public string AuthAgentCodeIn { get; set; }
        public int? SeatID { get; set; }
        public string SeatType { get; set; }
        public int? CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public string SysRemark { get; set; }
        public string SMSRemark { get; set; }
        public string RecStage { get; set; }
        public string PokerTranAgentRollStatus { get; set; }
        public DateTime? StartDT { get; set; }
        public DateTime? EndDT { get; set; }
        public decimal? ChipAmt { get; set; }
        public decimal? TableChipAmt { get; set; }
        public decimal? WinLossAmt { get; set; }
        public long? UpdBy { get; set; }
        public DateTime? UpdDT { get; set; }
    }

    public class AmtItem {

        public long PokerAgentRollCapitalRID { get; set; }
        public int? SeqNo { get; set; }
        public DateTime? CrtDate { get; set; }
        public Decimal? Amount { get; set; }
        public string Type { get; set; }
        public string LeaveAction { get; set; }
        public long? VoidBy { get; set; }
        public DateTime? VoidDT { get; set; }
        public string RecordState { get; set; }

    }
}
