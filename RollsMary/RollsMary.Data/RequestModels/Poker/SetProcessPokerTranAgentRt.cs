using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class SetProcessPokerTranAgentRt : BaseListRt {
        [DataMember]
        public long? PokerTranRID { get; set; }
        [DataMember]
        public string PokaiAppRID { get; set; }
        [DataMember]
        public long? pTableRID { get; set; }
        [DataMember]
        public string pRecStage { get; set; }
        [DataMember]
        public List<SetProcessPokerTranAgentItem> pAgentList { get; set; }
        [DataMember]
        public List<AmtItem> pChipAmtList { get; set; }
        [DataMember]
        public List<AmtItem> pTableChipAmtList { get; set; }
    }

    public class SetProcessPokerTranAgentItem {
        [DataMember]
        public long? PokerTranAgentRollRID { get; set; }
        [DataMember]
        public long? PokerAgentRollRID { get; set; }
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string AuthAgentCodeIn { get; set; }
        [DataMember]
        public int? SeatID { get; set; }
        [DataMember]
        public string SeatType { get; set; }
        [DataMember]
        public int? CompNo { get; set; }
        [DataMember]
        public string CageCodeIn { get; set; }
        [DataMember]
        public string SysRemark { get; set; }
        [DataMember]
        public string SMSRemark { get; set; }
        [DataMember]
        public string RecStage { get; set; }
        [DataMember]
        public string PokerTranAgentRollStatus { get; set; }
        [DataMember]
        public DateTime? StartDT { get; set; }
        [DataMember]
        public DateTime? EndDT { get; set; }
        [DataMember]
        public decimal? ChipAmt { get; set; }
        [DataMember]
        public decimal? TableChipAmt { get; set; }
        [DataMember]
        public decimal? WinLossAmt { get; set; }
        [DataMember]
        public long? UpdBy { get; set; }
        [DataMember]
        public DateTime? UpdDT { get; set; }

        [DataMember]
        public string PlayType { get; set; }

        [DataMember]
        public string CustType { get; set; }

        [DataMember]
        public long CustRid { get; set; }

        [DataMember]
        public string CustCName { get; set; }

        [DataMember]
        public string CustNickName { get; set; }

        [DataMember]
        public string CustIDType { get; set; }

        [DataMember]
        public string CustIDNo { get; set; }

        [DataMember]
        public string CustRemark { get; set; }
    }

    public class AmtItem {
        [DataMember]
        public long PokerAgentRollCapitalRID { get; set; }
        [DataMember]
        public int? SeqNo { get; set; }
        [DataMember]
        public DateTime? CrtDate { get; set; }
        [DataMember]
        public Decimal? Amount { get; set; }
        [DataMember]
        public string Type { get; set; }
        [DataMember]
        public string LeaveAction { get; set; }
        [DataMember]
        public long? VoidBy { get; set; }
        [DataMember]
        public DateTime? VoidDT { get; set; }
        [DataMember]
        public string RecordState { get; set; }

    }
}
