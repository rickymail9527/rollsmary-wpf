using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public class GetSMSRoomBookingRt : BaseSMSRt {
        [DataMember]
        public long? pBookingRoomRowID { get; set; }
        [DataMember]
        public string pGuid { get; set; }
        [DataMember]
        public string pLangCd { get; set; }

    }
}