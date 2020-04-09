using Microstar.Navigator.MvvmSharp;
using System;

namespace CRM.Booking.Model {
    [Serializable]
    public class BookedHotelModel : MvvmObserver {
        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            set { this.SetValue(ref __hotelName, value); }
        }

        private int __bookedQty;
        public int BookedQty {
            get { return __bookedQty; }
            set { this.SetValue(ref __bookedQty, value); }
        }
    }
}
