using System.Collections.Generic;

namespace RollsMary.Poker.PokerService {
    public partial class GetPokerAgentRollManagementLstResult {
        private bool __wIsSelected = false;
        public bool wIsSelected { get { return __wIsSelected; } set { __wIsSelected = value; RaisePropertyChanged("wIsSelected"); } }

        private List<GetPokerAgentRollDtl_ByRowIDResult> _wPokerAgentRollSubList;
        public List<GetPokerAgentRollDtl_ByRowIDResult> wPokerAgentRollSubList {
            get {

                return _wPokerAgentRollSubList;
            }
            set {
                _wPokerAgentRollSubList = value;
                RaisePropertyChanged("wPokerAgentRollSubList");
            }
        }
    }

}
