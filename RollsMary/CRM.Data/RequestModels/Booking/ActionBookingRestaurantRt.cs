using CRM.Data.DataContext;
using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingRestaurantRt : BaseRt {
        [DataMember]
        public ActionBookingRestaurant pResult { get; set; }
    }
}
