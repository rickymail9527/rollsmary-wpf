using RollsMary.Share.Resources;

namespace CRM.Booking.BookingReceipt {

    public sealed class GetBookingReceiptRt {
        public string FunctionCd { get; set; }
        public string CustomerName { get; set; }
        public string CustomerPhone { get; set; }
        public string CreateUsrName { get; set; }
        public string UpdateUsrName { get; set; } = Lang.wUpdateUsrName; //批准人永遠固定為〖莊樹賢〗
        public string ReceitNo { get; set; }
        public string PayMethod { get; set; }
        public string CurrencyType { get; set; }
        public BookingRt[] Bookings { get; set; }
    }
}