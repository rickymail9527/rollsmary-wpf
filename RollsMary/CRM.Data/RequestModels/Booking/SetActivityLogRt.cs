using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetActivityLogRt : BaseListRt {

        [DataMember]
        public List<SetActivityLogResult> pLst { get; set; }
        
    }
}