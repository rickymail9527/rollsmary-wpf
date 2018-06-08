using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetSpaListRp : BaseListRp {
        [DataMember]
        public List<GetSpaListResult> wLst { get; set; }
    }
}