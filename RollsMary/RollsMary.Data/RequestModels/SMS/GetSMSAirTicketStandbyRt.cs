using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {
    [DataContract]
    public class GetSMSAirTicketStandbyRt : BaseSMSRt {
        [DataMember]
        public long? pPassengerBookingRid { get; set; }
        [DataMember]
        public string pGuid { get; set; }
        [DataMember]
        public string pLangCd { get; set; }

    }
}