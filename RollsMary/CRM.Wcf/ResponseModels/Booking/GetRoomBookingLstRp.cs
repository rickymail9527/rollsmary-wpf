using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetRoomBookingLstRp : BaseRp {

        [DataMember]
        public List<GetRoomBookingLstResult> wLst { get; set; }
    }
}