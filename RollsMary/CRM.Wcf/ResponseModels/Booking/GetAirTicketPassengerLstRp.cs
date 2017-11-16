using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Booking
{
    [DataContract]
    public class GetAirTicketPassengerLstRp : BaseListRp {
        [DataMember]
        public List<GetAirTicketPassengerLstResult> wLst { get; set; }
    }
}