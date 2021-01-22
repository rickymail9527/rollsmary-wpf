namespace CRM.Booking.BookingReceipt.BookingModels {
    public sealed class AdditionalExpenesInfo : BookingInfo {
        public string BookerName { get; set; }
        public string ExpType { get; set; }
        public string ExpSubType { get; set; }
        public override string ToString() {
            return base.ToString() +
                string.Format("登录人名：{0}\r\n", this.BookerName) +
                $"{string.Join("-", string.IsNullOrWhiteSpace(this.ExpType) ? null : this.ExpType, string.IsNullOrWhiteSpace(this.ExpSubType) ? null : this.ExpSubType).Trim('-')}";
        }
    }
}
