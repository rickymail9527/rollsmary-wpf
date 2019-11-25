using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class GetTableRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }


        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pTableCName { get; set; }

        [DataMember]
        public string pRoomCName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }

        [DataMember]
        public int? pPageNumber { get; set; }
    }
}