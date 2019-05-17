using System;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingFerryInfo : BookingInfo {
        public string TicketType { get; set; }
        public string Route { get; set; }
        public string TravalClass { get; set; }
        public DateTime? DepartureDateTime { get; set; }

        public override string ToString() {
            return base.ToString() +
                $"{(string.IsNullOrWhiteSpace(this.TicketType) ? null : $"{this.TicketType}, ")}{this.TravalClass}{(string.IsNullOrWhiteSpace(this.TicketType) && string.IsNullOrWhiteSpace(this.TravalClass) ? null : "\r\n")}" +
                $"{(string.IsNullOrWhiteSpace(this.Route) ? null : $"{this.Route}\r\n")}" +
                $"{this.DepartureDateTime?.ToString("yyyy-M-d HH:mm")}";
        }
    }
}