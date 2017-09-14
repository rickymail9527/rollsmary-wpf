using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAllotmentsofFerryRecordRt : BaseListRt {
        [DataMember]
        public long? pRouteRid { get; set; }
        [DataMember]
        public string pTicketType { get; set; }
        [DataMember]
        public string wStatus { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
        [DataMember]
        public bool pwIsVisibleCnt { get; set; }
        [DataMember]
        public string pwSvCtrCode { get; set; }
        [DataMember]
        public string pwTicketNo { get; set; }

        [DataMember]
        public string pInitialsTkt { get; set; }
    }

}
