using CRM.Booking.BookingService;

namespace CRM.Booking.Model {
    public class HotelRequestDtlModel : GetHotelRequestDtlResult {
        //是否可以對當前酒店進行派房（只有中央客戶服務部與當前登錄場館可以派房）
        private bool isAssignRoomEnabled = true;
        public bool IsAssignRoomEnabled {
            get { return isAssignRoomEnabled; }
            set {
                if (this.isAssignRoomEnabled != value) {
                    this.isAssignRoomEnabled = value;
                    this.RaisePropertyChanged("IsAssignRoomEnabled");
                }
            }
        }
    }
}
