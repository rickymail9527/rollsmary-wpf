using System;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerTranAgentLstForPlaceV2Rt : BaseListRt {
        [DataMember]
        public long? pPokerTranRID { get; set; }

        [DataMember]
        public long? pTableRID { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public DateTime? pPokerDate { get; set; }








    }
}
