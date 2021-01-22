using System;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerReserveLstRt : BaseListRt {
        [DataMember]
        public long? pPokerTranRID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pGameType { get; set; }

        [DataMember]
        public string pPokerTranRecStage { get; set; }

        [DataMember]
        public string pTableCodeIn { get; set; }

        [DataMember]
        public DateTime? pPokerDate { get; set; }
    }
}
