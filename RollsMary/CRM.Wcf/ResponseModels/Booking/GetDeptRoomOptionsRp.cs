using CRM.Data.DataContext.BookingDataContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRoomOptionsRp : BaseRp {
        [DataMember]
        public GetDeptRoomOptionsResult Options { get; set; }
    }
}