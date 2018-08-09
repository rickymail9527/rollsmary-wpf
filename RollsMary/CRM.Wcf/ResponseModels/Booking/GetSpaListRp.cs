using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetSpaListRp : BaseRp {
        [DataMember]
        public List<GetSpaListResult> wLst { get; set; }
    }
}