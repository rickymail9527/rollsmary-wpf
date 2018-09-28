using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelBookingsByRequestRidRt : BaseRt {

        [DataMember]
        public long pRequestRid { get; set; }

    }
}
