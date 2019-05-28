using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetPokerInsuranceRatioRt : BaseListRt {

        [DataMember]
        public List<PokerInsuranceRatioItem> pLst { get; set; }
    }

    public class PokerInsuranceRatioItem : BaseListRt {

        [DataMember]
        public long PokerInsTranRID { get; set; }
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public decimal Ratio { get; set; }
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
