namespace RollsMary.Poker.Model {
    public class PokerCentreConfirmModel : Share.Models.ModelBase {
        public string wPokerCentreConfirmCard { get; set; }

        public string wCName { get; set; }

        public string wCurrCode { get; set; }

        public decimal? wChipAmt { get; set; }

        public string wRemark { get; set; }

        public bool wIsKey { get; set; }

        public string pTitle { get; set; }

        public string wAgentCodeIn_Display { get; set; }

        public string wFundActionType { get; set; }

        public string wFundActionType_Display { get; set; }

    }
}
