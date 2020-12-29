using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRoomRequestHotelLstRp : BaseRp {
        [DataMember]
        public List<GetDeptRoomRequestHotelLstResult> wLst { get; set; }
    }
}