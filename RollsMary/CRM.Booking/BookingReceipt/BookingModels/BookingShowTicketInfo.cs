using RollsMary.Share.Resources;
using System;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingShowTicketInfo : BookingInfo {
        public string BookerName { get; set; }
        public string ShowName { get; set; }
        public string TicketType { get; set; }
        public DateTime? ShowTime { get; set; }

        public override string ToString() {
            return base.ToString() +
                $"{Lang.wBookerName}：{this.BookerName}\r\n" +
                $"{(string.IsNullOrWhiteSpace(this.ShowName) ? null : $"{this.ShowName}, ")}{this.TicketType}{(string.IsNullOrWhiteSpace(this.ShowName) && string.IsNullOrWhiteSpace(this.TicketType) ? null : "\r\n")}" +
                $"{this.ShowTime?.ToString("yyyy-M-d")}";
        }
    }
}