using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetProcessPokerSettlementRt : BaseListRt {

        [DataMember]
        public long? pPokerTranRID { get; set; }

        [DataMember]
        public string pPokaiAppRID { get; set; }

        [DataMember]
        public long? pPokerInsTranRID { get; set; }

        [DataMember]
        public decimal? pPokerInsBalChipAmt { get; set; }

        [DataMember]
        public List<SetProcessPokerTranAgentItem> pAgentList { get; set; }

        [DataMember]
        public List<InsRatioItem> pInsRatioList { get; set; }

        [DataMember]
        public char? pActionType { get; set; }

        [DataMember]
        public int? pMainCompNo { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

    }
    public class SetProcessPokerSettlementAgentItem {
        public long? PokerTranAgentRollRID { get; set; }
        public long? PokerAgentRollRID { get; set; }
        public string AgentCodeIn { get; set; }
        public string AuthAgentCodeIn { get; set; }
        public int? SeatID { get; set; }
        public string SeatType { get; set; }
        public string SysRemark { get; set; }
        public string SMSRemark { get; set; }
        public string RecStage { get; set; }
        public DateTime? StartDT { get; set; }
        public DateTime? EndDT { get; set; }
        public decimal? ChipAmt { get; set; }
        public decimal? TableChipAmt { get; set; }
        public decimal? WinLossAmt { get; set; }
        public long? UpdBy { get; set; }
        public DateTime? UpdDT { get; set; }
    }




    public class AgentListItem : BaseListRt {

        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string RecStage { get; set; }
        [DataMember]
        public decimal? CapitalAmt { get; set; }
        [DataMember]
        public decimal? ChipAmt { get; set; }
        [DataMember]
        public decimal? TableChipAmt { get; set; }
        [DataMember]
        public decimal? WinLossAmt { get; set; }
    }

    public class InsRatioItem : BaseListRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public decimal Ratio { get; set; }

        [DataMember]
        public string RecordState { get; set; }

    }

}
