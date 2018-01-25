using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetPersonListRp : BaseListRp {
        [DataMember]
        public List<GetPersonList_BookingResult> wLst { get; set; }
    }
}