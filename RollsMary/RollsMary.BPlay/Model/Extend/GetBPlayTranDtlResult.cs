namespace RollsMary.BPlay.BPlayService {

    public partial class GetBPlayTranDtlResult {


        public decimal wRealWinLoss {
            get {
                return wWinLoss + (wBPlayCashAmt ?? 0) + (wTips ?? 0);
            }
            set { }
        }



    }
}