using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking
{
    public class GetBookingVisaLstRp : BaseListRp
    {
        [DataMember]
        public List<GetBookingVisaLstResult> wLst { get; set; }
    }
}