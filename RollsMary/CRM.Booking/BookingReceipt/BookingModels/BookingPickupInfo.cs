using System;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingPickupInfo : BookingInfo {
        public string PickupType { get; set; }
        public DateTime? DateTime { get; set; }

        public override string ToString() {
            return base.ToString() +
                $"{(string.IsNullOrWhiteSpace(this.PickupType) ? null : $"{this.PickupType}\r\n")}" +
                $"{this.DateTime?.ToString("yyyy-M-d HH:mm")}";
        }
    }
}