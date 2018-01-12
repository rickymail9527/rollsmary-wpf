using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetRoomRequestSummaryLstRp : BaseListRp {
        [DataMember]
        public List<GetRoomRequestSummaryLstResult> wLst { get; set; }
    }
}