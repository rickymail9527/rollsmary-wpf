namespace RollsMary.Poker.PokerService {
    public partial class GetPokerTranCentreResponse_ByRowIDResult {
        public bool IsShowReturnBtn {
            get {
                if (this.TranType.EndsWith("O")) {
                    return true;
                }
                return false;
            }
        }
    }
}
