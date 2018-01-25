using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingTourGuideLstRp : BaseListRp {
        [DataMember]
        public List<GetBookingTourGuideLstResult> wLst { get; set; }
    }

}