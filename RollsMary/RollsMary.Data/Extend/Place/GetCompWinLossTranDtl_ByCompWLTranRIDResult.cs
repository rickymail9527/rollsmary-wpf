using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.PlaceContext {
    public partial class GetCompWinLossTranDtl_ByCompWLTranRIDResult {
        private string _RecordState = "N";
        private decimal _wDisplaySumWinLossAmt;
        private decimal _wDisplaySumBuyChipAmt;
        private decimal _wDisplaySumCasinoWinLossAmt;
        private decimal _wSumAmt;

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        [DataMember]
        public decimal wDisplaySumWinLossAmt {
            get { return (wSumWinLossAmt) + wWinLossAmt; }
            set { _wDisplaySumWinLossAmt = value; }
        }

        [DataMember]
        public decimal wDisplaySumBuyChipAmt {
            get { return (wSumBuyChipAmt) + wBuyChipAmt; }
            set { _wDisplaySumBuyChipAmt = value; }
        }

        [DataMember]
        public decimal wDisplaySumCasinoWinLossAmt {
            get { return (wSumCasinoWinLossAmt) + wCasinoWinLossAmt; }
            set { _wDisplaySumCasinoWinLossAmt = value; }
        }

        [DataMember]
        public decimal wSumAllAmt {
            get { return wWinLossAmt + wBuyChipAmt + wCasinoWinLossAmt; }
            set { _wSumAmt = value; }
        }
    }
}
