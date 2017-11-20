using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingPickUpRp : BaseListRp {
        [DataMember]
        public List<GetBookingPickUpResult> wLst { get; set; }
    }

}