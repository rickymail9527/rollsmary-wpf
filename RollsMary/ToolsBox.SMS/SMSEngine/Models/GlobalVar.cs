namespace SMSEngine.Models {

    public partial class GlobalVar {

        public bool ExchangeRateValued { get; set; }

        public bool ExchangeRate2Valued { get; set; }

        public string Lang { get; set; }

        public bool GlobalSet(string pName, dynamic pValue) {
            switch (pName) {
                case "ExchangeRateValued":
                    ExchangeRateValued = pValue;
                    break;

                case "ExchangeRate2Valued":
                    ExchangeRate2Valued = pValue;
                    break;

                case "Lang":
                    Lang = pValue;
                    break;
            }
            return true;
        }
    }
}