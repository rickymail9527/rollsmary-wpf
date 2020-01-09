using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetPokerCommSetRt : BaseListRt {

        [DataMember]
        public List<PokerCommSetItem> pLst { get; set; }

    }

    public class PokerCommSetItem : BaseListRt {

        [DataMember]
        public long? RowID { get; set; }
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public decimal? CommRate { get; set; }
        [DataMember]
        public string YearMth { get; set; }
        [DataMember]
        public string RecStatus { get; set; }
        [DataMember]
        public long? UpdBy { get; set; }
        [DataMember]
        public DateTime? UpdDT { get; set; }
        [DataMember]
        public long? CrtBy { get; set; }
        [DataMember]
        public DateTime? CrtTimestamp { get; set; }

        [DataMember]
        public decimal? DefalultDownLvlCommRate { get; set; }

        [DataMember]
        public string RecordState { get; set; }


    }
}
