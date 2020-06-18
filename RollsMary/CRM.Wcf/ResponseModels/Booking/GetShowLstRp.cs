using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetShowLstRp : BaseRp {
        [DataMember]
        public List<GetShowLst_BookingResult> wLst { get; set; }
    }
}