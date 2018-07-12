namespace RollsMary.Share.Global {

    public enum CardReadErrorCode {

        /// <summary>
        /// No error
        /// </summary>
        NONE = 0,

        /// <summary>
        /// No supported card reader installed
        /// </summary>
        READER_NOT_READ = 0,

        /// <summary>
        /// No card detected
        /// </summary>
        NO_CARD_DETECTED,

        /// <summary>
        /// Card operation timeout
        /// </summary>
        CARD_OPERATION_TIMEOUT
    }
}