using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetCheckInServiceRp : BaseListRp{
        [DataMember]
        public List<SetCheckInServiceResult> wLst { get;set;}
    }
}