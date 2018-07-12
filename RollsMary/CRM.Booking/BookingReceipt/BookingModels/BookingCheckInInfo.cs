using RollsMary.Share.Resources;
using System;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingCheckInInfo : BookingInfo {
        public string BookerName { get; set; }
        public string FlightNo { get; set; }
        public string DeptName { get; set; }
        public DateTime? DateTime { get; set; }

        public override string ToString() {
            return base.ToString() +
                $"{Lang.wBookerName}：{this.BookerName}\r\n" +
                $"{(string.IsNullOrWhiteSpace(this.DeptName) ? null : $"{this.DeptName}\r\n")}" +
                $"{this.DateTime?.ToString("yyyy-M-d HH:mm")}";
        }
    }
}