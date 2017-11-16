using RollsMary.Share.Resources;
using System;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingRoomInfo : BookingInfo {
        public string BookerName { get; set; }
        public string HotelName { get; set; }
        public string RoomType { get; set; }
        public DateTime StartDateTime { get; set; }
        public DateTime EndDataTime { get; set; }

        public override string ToString() {
            return base.ToString() +
                $"{Lang.wBookerName}：{this.BookerName}\r\n" +
                $"{(string.IsNullOrWhiteSpace(this.HotelName) ? null : $"{this.HotelName},")}{(string.IsNullOrWhiteSpace(this.RoomType) ? null : $"{this.RoomType}")}{(string.IsNullOrWhiteSpace(this.HotelName) && string.IsNullOrWhiteSpace(this.RoomType) ? null : "\r\n")}" +
                $"{this.StartDateTime.ToString(Lang.wMonthDayFormat)}{Lang.txtRoomCheckIn}，{this.EndDataTime.ToString(Lang.wMonthDayFormat)}{Lang.txtCheckOut}（{this.EndDataTime.Date.Subtract(this.StartDateTime.Date).TotalDays}{Lang.txtNigth}）";
        }
    }
}