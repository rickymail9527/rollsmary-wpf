using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Booking
{
    [DataContract]
    public class GetAirTicketRouteLstRp : BaseListRp {
        [DataMember]
        public List<GetAirTicketRouteLstResult> wLst { get; set; }
    }
}