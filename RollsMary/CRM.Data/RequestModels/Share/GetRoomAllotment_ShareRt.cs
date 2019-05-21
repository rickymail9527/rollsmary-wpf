using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetRoomAllotment_ShareRt : BaseListRt {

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