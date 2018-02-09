using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingVisaRt : BaseListRt {
        [DataMember]
        public string pBookingStatus { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
        [DataMember]
        public Int64 pwTravelPackageRid { get; set; }
        [DataMember]
        public string pwTravelPackageStatus { get; set; }
        [DataMember]
        public long pBookingRid { get; set; }
    }
}
