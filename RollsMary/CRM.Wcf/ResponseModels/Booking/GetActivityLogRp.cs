using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetActivityLogRp : BaseListRp {

        [DataMember]
        public List<GetActivityLogResult> wLst { get; set; }
    }
}