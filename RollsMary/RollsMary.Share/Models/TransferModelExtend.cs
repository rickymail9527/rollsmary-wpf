namespace RollsMary.Share.Models {

    public class TransferModelExtend {
        /// <summary>
        /// Transfer Detail
        /// </summary>
        public EasybetDataModel wEasybetData { get; set; }

        public long wTelebetWalletRowID { get; set; }
    }

    public class EasybetDataModel {
        private long _wTelebetTranDtlRowID = 0;
        /// <summary>
        /// EasyBet FundIn Record RowID
        /// </summary>
        public long wTelebetTranDtlRowID { get { return _wTelebetTranDtlRowID; } set { _wTelebetTranDtlRowID = value; } }

    }
}