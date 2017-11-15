using RollsMary.Share.Resources;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingLeadingServiceInfo : BookingInfo {
        public string Region { get; set; }
        public int? NoOfPolice { get; set; }

        public override string ToString() {
            return base.ToString() +
                   $"{(string.IsNullOrWhiteSpace(this.Region) ? null : $"{this.Region}\r\n")}" +
                   $"{Lang.wNoOfPolice}：{this.NoOfPolice}";
        }
    }
}