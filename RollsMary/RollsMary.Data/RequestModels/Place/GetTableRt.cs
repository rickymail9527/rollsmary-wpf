using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetTableRt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pTableCName { get; set; }

        [DataMember]
        public string pRoomCName { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}