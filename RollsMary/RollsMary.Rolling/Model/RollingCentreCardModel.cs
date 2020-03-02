namespace RollsMary.Rolling.Model {
    public class RollingCentreCardModel : Share.Models.ModelBase {

        public string wCardCode { get; set; }

        public decimal wShareCreditAmount { get; set; }

        public decimal wCashAmount { get; set; }

        public decimal wIOUAmount { get; set; }

        public decimal wCIOUAmount { get; set; }

        public decimal wMTHINTAmount { get; set; }

    }
}
