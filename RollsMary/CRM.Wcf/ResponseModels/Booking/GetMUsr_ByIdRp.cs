using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetMUsr_ByIdRp : BaseListRp {
        [DataMember]
        public List<GetMUsr_ById_BookingResult> wLst { get; set; }
    }
}