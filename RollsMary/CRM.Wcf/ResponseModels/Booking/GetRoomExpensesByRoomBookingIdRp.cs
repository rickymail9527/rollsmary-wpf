using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetRoomExpensesByRoomBookingIdRp : BaseListRp {

        [DataMember]
        public List<GetRoomExpensesByRoomBookingIdResult> wLst { get; set; }

    }
}