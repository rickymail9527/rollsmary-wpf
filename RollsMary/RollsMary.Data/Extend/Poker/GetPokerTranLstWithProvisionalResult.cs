using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetPokerTranLstWithProvisionalResult {

        private int __TotalPlayer = 0;

        [DataMember]
        public int TotalPlayer {
            get {
                return __TotalPlayer;
            }
            set { __TotalPlayer = value; }
        }
    }
}
