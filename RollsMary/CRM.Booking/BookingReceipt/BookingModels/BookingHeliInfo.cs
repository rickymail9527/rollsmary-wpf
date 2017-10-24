using RollsMary.Share.Resources;
using System;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingHeliInfo : BookingInfo {
        public string BookerName { get; set; }
        public string Route { get; set; }
        public DateTime? DepartureDateTime { get; set; }

        public override string ToString() {
            return base.ToString() +
                $"{Lang.wBookerName}：{this.BookerName}\r\n" +
                $"{(string.IsNullOrWhiteSpace(this.Route) ? null : $"{this.Route}\r\n")}" +
                $"{this.DepartureDateTime?.ToString("yyyy-M-d HH:mm")}";
        }
    }
}