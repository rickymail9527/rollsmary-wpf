using RollsMary.Share.Resources;
using System;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingPrivatePlaneInfo : BookingInfo {
        public string BookerName { get; set; }
        public string Route { get; set; }
        public DateTime? DepartureDateTime { get; set; }
        public DateTime? ReturnDateTime { get; set; }

        public override string ToString() {
            return base.ToString() +
                   $"{Lang.wBookerName}：{this.BookerName}\r\n" +
                   $"{(string.IsNullOrWhiteSpace(this.Route) ? null : $"{this.Route}\r\n")}" +
                   $"{(this.DepartureDateTime == null ? null : $"{Lang.wDepartureDateTime1}：{this.DepartureDateTime.Value.ToString("yyyy-M-d HH:mm")}\r\n")}" +
                   $"{(this.ReturnDateTime == null ? null : $"{Lang.wReturnDepartTime1}：{this.ReturnDateTime?.ToString("yyyy-M-d HH:mm")}")}";
        }
    }
}