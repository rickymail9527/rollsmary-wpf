using System;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingRt {
        public long? BookingRid { get; set; }
        public string BookingRefNo { get; set; }
        public string BookingType { get; set; }
        public DateTime? DebitDate { get; set; }
        public decimal? UnitPrice { get; set; }
        public int? Quantity { get; set; }
        public BookingInfo[] Contents { get; set; }
    }
}