using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingCheckInServiceByTravelPkgRidRt : BaseRt {
        [DataMember]
        public long pTravelPkgRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
