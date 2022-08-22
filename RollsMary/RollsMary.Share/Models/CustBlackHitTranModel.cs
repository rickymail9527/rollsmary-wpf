namespace RollsMary.Share.Models {
    public class CustBlackHitTranModel {
        public int? CompNo { get; set; }

        public string CageCodeIn { get; set; }

        public string AgentCodeIn { get; set; }

        public string CustFromDB { get; set; }

        public long? CustomerRID { get; set; }

        public string LogTransferType { get; set; }

        public string LogTranType { get; set; }

        public string LogFinancialTranType { get; set; }

        public string LogActionType { get; set; }

        public string UUID { get; set; }

        public string TranNo { get; set; }


        public long? AuthBy { get; set; }

        public long? UpdBy { get; set; }

    }

}