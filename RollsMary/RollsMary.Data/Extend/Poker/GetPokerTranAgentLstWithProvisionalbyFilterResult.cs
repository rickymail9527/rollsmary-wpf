using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetPokerTranAgentLstWithProvisionalbyFilterResult {

        [DataMember]
        private bool _Confirm = false;

        [DataMember]
        public bool Confirm {
            get { return _Confirm; }
            set { _Confirm = value; }
        }
    }
}
