namespace RollsMary.Queue.Model {
    public class ApiInternalResult {
        /// <summary>
        /// 01 – Success, other number for error code
        /// </summary>
        public string Code { get; set; }

        public string Result { get; set; }
        /// <summary>
        /// Message ID or other msg
        /// </summary>
    }
}
