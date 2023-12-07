using System;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingTourGuideInfo : BookingInfo {
        public string Region { get; set; }
        public DateTime? DateTime { get; set; }

        public override string ToString() {
            return base.ToString() +
                $"{(string.IsNullOrWhiteSpace(this.Region) ? null : $"{this.Region}\r\n")}" +
                $"{this.DateTime?.ToString("yyyy-M-d HH:mm")}";
        }
    }
}