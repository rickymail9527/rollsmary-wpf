using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptRequsetRoomRt : BaseRt {
        [DataMember]
        public SetDeptRequsetRoomResult pDeptReqRoom { get; set; }
    }
}
