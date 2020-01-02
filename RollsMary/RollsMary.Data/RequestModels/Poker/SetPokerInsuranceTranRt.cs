using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetPokerInsuranceTranRt : BaseListRt {

        [DataMember]
        public List<PokerInsuranceTranitem> pLst { get; set; }
    }

    public class PokerInsuranceTranitem : BaseListRt {

        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long PokerTranRID { get; set; }
        [DataMember]
        public string PokerTranRefNo { get; set; }
        [DataMember]
        public int SeqNo { get; set; }
        [DataMember]
        public decimal CapitalChipAmt { get; set; }
        [DataMember]
        public decimal SysBalChipAmt { get; set; }
        [DataMember]
        public decimal BalChipAmt { get; set; }
        [DataMember]
        public decimal WinLossAmt { get; set; }
        [DataMember]
        public DateTime StartDT { get; set; }
        [DataMember]
        public DateTime EndDT { get; set; }
        [DataMember]
        public char RecStatus { get; set; }
        [DataMember]
        public long UpdBy { get; set; }
        [DataMember]
        public DateTime UpdDT { get; set; }
        [DataMember]
        public long CrtBy { get; set; }
        [DataMember]
        public DateTime CrtTimestamp { get; set; }
        [DataMember]
        public string RecordState { get; set; }
    }
}
