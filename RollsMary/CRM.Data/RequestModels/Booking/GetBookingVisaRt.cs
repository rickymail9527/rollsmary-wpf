using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingVisaRt : BaseRt {
        [DataMember]
        public long pTravelPackageRid { get; set; }

        [DataMember]
        public string pTravelPackageStatus { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
