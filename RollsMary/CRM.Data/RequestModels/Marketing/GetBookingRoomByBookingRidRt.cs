using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetBookingRoomByBookingRidRt : BaseRt {
        [DataMember]
        public long pBookingRid { get; set; } = 0;        
    }
}
