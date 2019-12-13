using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetFollowStaffScheduleRp : BaseRp {
        [DataMember]
        public List<GetFollowStaffScheduleResult> wLst { get; set; }
    }
}