using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetPokerAgentLevelRt : BaseListRt {

        [DataMember]
        public List<SetPokerAgentLevelItem> pLst { get; set; }

    }
    public class SetPokerAgentLevelItem : BaseListRt {

        [DataMember]
        public long? RowID { get; set; }
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string PokerAgentCode { get; set; }
        [DataMember]
        public int PokerAgentLevel { get; set; }
        [DataMember]
        public string LvlAgentCodeIn { get; set; }
        [DataMember]
        public string YearMth { get; set; }
        [DataMember]
        public string RecStatus { get; set; }
        [DataMember]
        public string ExpireYearMth { get; set; }
        [DataMember]
        public DateTime? ExpireDate { get; set; }
        [DataMember]
        public string IsPokerShare { get; set; }
        [DataMember]
        public string PokerShareGrp { get; set; }
        [DataMember]
        public string PokerAgentNo { get; set; }
        [DataMember]
        public long? UpdBy { get; set; }
        [DataMember]
        public DateTime? UpdDT { get; set; }
        public long? CrtBy { get; set; }
        [DataMember]
        public DateTime? CrtTimestamp { get; set; }
        [DataMember]
        public string RecordState { get; set; }
    }

}
