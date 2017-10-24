using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public sealed class GetBookingHotelByBookingRidRt : BaseRt {
        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }
    }
}
