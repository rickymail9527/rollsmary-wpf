using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetProcessPokerAddCapitalRequestRt : BaseListRt {


        [DataMember]
        public List<PokerAddCapitalItem> PokerAddCapitalList { get; set; }

        [DataMember]
        public int MainCompNo { get; set; }



    }

    public class PokerAddCapitalItem : BaseListRt {

        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public string CapitalType { get; set; }
        [DataMember]
        public long PokerAgentRollRID { get; set; }
        [DataMember]
        public long PokerTranRID { get; set; }
        [DataMember]
        public string PokaiAppRID { get; set; }
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string RecStage { get; set; }

        [DataMember]
        public decimal CapitalAmt { get; set; }

        [DataMember]
        public decimal CapitalMAmt { get; set; }

        [DataMember]
        public decimal CapitalCashAmt { get; set; }

        [DataMember]
        public decimal CompCommRate { get; set; }

        [DataMember]
        public decimal AgentCommRate { get; set; }

        [DataMember]
        public long UpdBy { get; set; }

        [DataMember]
        public string UUID { get; set; }

        [DataMember]
        public string HasIVR { get; set; }

        [DataMember]
        public string IVRPWD { get; set; }

        [DataMember]
        public decimal ChipAmt { get; set; }

    }
}
