namespace RollsMary.Poker.PokerService {
    public partial class GetPokerTranCentreRequestResult {
        public bool IsAllowReject {
            get {
                if (this.RecType == "FUND_IN" || this.RecType == "FILL") {
                    return true;
                }
                return false;
            }
            set { }
        }
    }
}
