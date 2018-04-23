using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetServiceCounterRp : BaseListRp
    {

        [DataMember]
        public List<GetServiceCounter_BookingResult> wLst { get; set; }
    }
}