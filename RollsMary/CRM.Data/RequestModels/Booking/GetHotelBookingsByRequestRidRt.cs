using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelBookingsByRequestRidRt : BaseListRt {

        [DataMember]
        public long pRequestRid { get; set; }

    }
}
