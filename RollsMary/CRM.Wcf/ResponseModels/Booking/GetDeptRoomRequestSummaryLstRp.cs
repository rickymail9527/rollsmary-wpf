using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRoomRequestSummaryLstRp : BaseRp {
        [DataMember]
        public List<GetDeptRoomRequestSummaryLstResult> wLst { get; set; }
    }
}