namespace RollsMary.Queue.Model {

    public class OpsCurrencyPeriodParamModel {
        /*	wPeriodCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6)*/
        /// <summary>
        /// wKey
        /// </summary>
        public string wPeriodCodeIn { get; set; }

        /// <summary>
        /// wValueFirst
        /// </summary>
        public string wYearMth { get; set; }
        /// <summary>
        /// wValueSecond
        /// </summary>

        public string wCurrCode { get; set; }
        /// <summary>
        /// wValueThird
        /// </summary>
        public decimal? wFxRate { get; set; }

    }
}
