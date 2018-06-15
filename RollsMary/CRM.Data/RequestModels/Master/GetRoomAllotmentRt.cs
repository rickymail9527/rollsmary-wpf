using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetRoomAllotmentRt : BaseListRt {

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public long? pwHotelRid { get; set; }

        [DataMember]
        public long? pwServiceCounterRid { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }
}