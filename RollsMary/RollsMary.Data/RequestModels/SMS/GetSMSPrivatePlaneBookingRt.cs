using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public class GetSMSPrivatePlaneBookingRt : BaseSMSRt {
        [DataMember]
        public long? pBookingRid { get; set; }
        [DataMember]
        public string pGuid { get; set; }
        [DataMember]
        public string pLangCd { get; set; }

    }
}