using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class SetProcessPokerAgentRollRt : BaseListRt {


        [DataMember]
        public List<PokerAgentRollItem> PokerAgentRollList { get; set; }

        [DataMember]
        public int MainCompNo { get; set; }



    }

    public class PokerAgentRollItem : BaseListRt {

        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string CardCode { get; set; }
        [DataMember]
        public long PokerAgentRollRID { get; set; }
        [DataMember]
        public int CompNo { get; set; }
        [DataMember]
        public string CageCodeIn { get; set; }
        [DataMember]
        public string RecType { get; set; }
        [DataMember]
        public string CurrCode { get; set; }

        [DataMember]
        public decimal CashAmt { get; set; }

        [DataMember]
        public decimal CapitalAmt { get; set; }

        [DataMember]
        public decimal ChipAmt { get; set; }

        [DataMember]
        public long UpdBy { get; set; }

    }
}
