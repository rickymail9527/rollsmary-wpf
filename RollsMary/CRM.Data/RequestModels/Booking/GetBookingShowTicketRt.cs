using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingShowTicketRt : BaseRt {
        [DataMember]
        public long pBookingRid { get; set; }
        [DataMember]
        public long pTravelPkgRid { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
