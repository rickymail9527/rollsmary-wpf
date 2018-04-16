namespace RollsMary.Data.DataContext {

    public partial class GetExpTranByFilterResult {
        private bool _wIsRoomExtent;
        private decimal _wAgentExpTotal;

        public bool wIsRoomExtent {
            get { return _wIsRoomExtent; }
            set { _wIsRoomExtent = value; }
        }

        public decimal wAgentExpTotal {
            get { return _wAgentExpTotal; }
            set { _wAgentExpTotal = value; }
        }
    }
}