namespace RollsMary.Share.Models {

    public class CurrencyModel {

        public string wCurrCode { get; set; }

        public string wCName { get; set; }

        public string wEName { get; set; }

        public string wCNameWithCurrCode { get { return wCName + wCurrCode; } }

        /// 日 RATE
        /// </summary>
        public System.Nullable<decimal> wFxRate { get; set; }

        public System.Nullable<decimal> wFxRateDivide { get; set; }

        /// <summary>
        /// 月 RATE
        /// </summary>
        public System.Nullable<decimal> wFxRate_Mth { get; set; }

        public System.Nullable<decimal> wFxRateDivide_Mth { get; set; }

        public string wToCurrCode { get; set; }

        public char wCurrCodeAvailable { get; set; }

        public string wToCName { get; set; }

        public string wToEName { get; set; }



    }
}