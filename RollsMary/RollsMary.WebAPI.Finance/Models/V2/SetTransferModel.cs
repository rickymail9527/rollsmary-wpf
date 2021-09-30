namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetTransferModel {
        public string wAgentCodeIn { get; set; }

        public string wCName { get; set; }

        public string wAgentCodeIn_Auth { get; set; }

        public string wCName_Auth { get; set; }

        public string wCurrCode { get; set; }

        public decimal wAmount { get; set; }

        public long wUpdBy { get; set; }

        public long wAuthBy { get; set; }

        public string wLocation { get; set; }
    }


    public class TransferReceiverModel {
        public string wAgentCodeDisplay { get; set; }
       
    }
}