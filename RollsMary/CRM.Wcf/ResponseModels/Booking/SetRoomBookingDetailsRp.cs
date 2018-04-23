using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetRoomBookingDetailsRp : BaseListRp {
        [DataMember]
        public List<SetRoomBookingDetailsResult> wLst { get; set; }
    }
}