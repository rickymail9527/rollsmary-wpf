using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetRoomBookingDetailsRp : BaseRp {

        [DataMember]
        public List<GetRoomBookingDetailsResult> wLst { get; set; }
    }
}