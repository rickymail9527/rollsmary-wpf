namespace RollsMary.BPlay.BPlayService {

    public partial class GetBPlayTranDtlResult {


        public decimal wRealWinLoss {
            get {
                return wWinLoss + wBPlayCashAmt + wTips ?? 0;
            }
            set { }
        }



    }
}