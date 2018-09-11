using RollsMary.Share.Resources;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingVisaInfo : BookingInfo {
        public string BookerName { get; set; }

        public override string ToString() {
            return $"{base.ToString()}{Lang.wBookerName}：{this.BookerName}";
        }
    }
}