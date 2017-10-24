using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionHotelBookingRequestRt : BaseRt {
        [DataMember]
        public ActionHotelRequestResult pResult { get; set; }

    }
}