using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetTicketCollectionPointRp : BaseListRp {

        [DataMember]
        public List<GetTicketCollectionPoint_BookingResult> wLst { get; set; }
    }
}