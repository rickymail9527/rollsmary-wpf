using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetPokerReserveWithPokerNickNameRt : BaseListRt {

        [DataMember]
        public string PokerNickName { get; set; }

        [DataMember]
        public string PokerAgentCodeIn { get; set; }


        [DataMember]
        public List<PokerReserveItem> pLst { get; set; }

    }

    public class PokerReserveItem : BaseListRt {

        [DataMember]
        public long? PokerReserveRID { get; set; }

        [DataMember]
        public string GameType { get; set; }

        [DataMember]
        public long? PokerAgentRollRID { get; set; }

        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public int CompNo { get; set; }

        [DataMember]
        public string CageCodeIn { get; set; }

        [DataMember]
        public long PokerTranRID { get; set; }

        [DataMember]
        public DateTime? PokerDate { get; set; }

        [DataMember]
        public DateTime? ReservedDT { get; set; }

        [DataMember]
        public int? ReservedCount { get; set; }

        [DataMember]
        public string RecStage { get; set; }


        [DataMember]
        public DateTime? CrtTimestamp { get; set; }

        [DataMember]
        public long? CrtBy { get; set; }

        [DataMember]
        public long? UpdBy { get; set; }

        [DataMember]
        public DateTime? UptDT { get; set; }

        [DataMember]
        public string RecordState { get; set; }

        [DataMember]
        public string IsInsertInvite { get; set; }

    }
}
