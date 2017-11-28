using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Booking
{
    [DataContract]
    public class GetPassengerTravelDocsRp : BaseListRp {
        [DataMember]
        public List<GetPassengerTravelDocsResult> wLst { get; set; }
    }
}