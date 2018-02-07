using CRM.Data.DataContext.BookingDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetBookingFerryTicketsAllotmentLstRp : BaseListRp {
        [DataMember]
        public List<GetBookingFerryTicketsAllotmentLstResult> wLst { get; set; }

    }
}