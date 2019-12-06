using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingRestaurantByBookingRidRt : BaseRt {
        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
