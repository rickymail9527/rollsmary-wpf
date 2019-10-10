namespace RollsMary.Share.Models {
    public class RollingCentreCheckOut_TransferV2Model {
        public int wRunID { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wType { get; set; }

        public decimal wAmount { get; set; }

        public decimal wPenalty { get; set; }

        public string wCurrCode { get; set; }

        public string wRefNo { get; set; }

        public long wRefRID { get; set; }

        public string wRemark { get; set; }

        public string wStoreType { get; set; }
    }
}
