namespace CRM.Booking.BookingReceipt {

    public abstract class BookingInfo {
        public string ServiceType { get; set; }

        public override string ToString() {
            return string.IsNullOrWhiteSpace(this.ServiceType) ? null : $"{this.ServiceType}\r\n";
        }
    }
}