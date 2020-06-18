using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelLstRt : BaseRt {
        [DataMember]
        public char pOnlyBaseHotel { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }
    }
}