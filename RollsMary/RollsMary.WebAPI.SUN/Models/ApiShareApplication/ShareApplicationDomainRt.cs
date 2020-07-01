namespace RollsMary.WebAPI.SUN.Models.ApiShareApplication {
    public class ShareApplicationDomainRt {
        public int? Quantity { get; private set; }
        public ShareApplicationDomainRt(int? pQuantity) {
            Quantity = pQuantity;
        }
    }
}