using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomAllotmentRt : BaseRt {

        [DataMember]
        public long pHotelRid { get; set; }

        [DataMember]
        public long pServiceCounterRid { get; set; }
    }
}