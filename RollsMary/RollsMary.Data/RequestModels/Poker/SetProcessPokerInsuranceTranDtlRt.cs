using System;
using System.Collections.Generic;
using System.Runtime.Serialization;



namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetProcessPokerInsuranceTranDtlRt : BaseListRt {

        [DataMember]
        public long pPokerTranRID { get; set; }

        [DataMember]
        public List<SetProcessPokerInsuranceTranDtlItem> pLst { get; set; }
    }

    public class SetProcessPokerInsuranceTranDtlItem : BaseListRt {

        [DataMember]
        public long? RowID { get; set; }
        [DataMember]
        public long? PokerInsTranRID { get; set; }
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string RecType { get; set; }
        [DataMember]
        public decimal? InsuranceAmt { get; set; }
        [DataMember]
        public decimal? InsuranceRate { get; set; }
        [DataMember]
        public int? Outs { get; set; }
        [DataMember]
        public char? RecStatus { get; set; }
        [DataMember]
        public string RecStage { get; set; }
        [DataMember]
        public decimal? Amount { get; set; }
        [DataMember]
        public long? UpdBy { get; set; }
        [DataMember]
        public DateTime? UpdDT { get; set; }
        [DataMember]
        public string CardDetail { get; set; }
        [DataMember]
        public long? CrtBy { get; set; }
        [DataMember]
        public DateTime? CrtTimestamp { get; set; }
        [DataMember]
        public string RecordState { get; set; }
    }

}
