using System;
using System.Collections.Generic;
using RollsMary.Share.Resources;

namespace RollsMary.Agent.AgentService {
    public partial class GetAgentSummary_BAmountByCurrCodeResult {
        private bool __wIsSelected = false;
        public bool wIsSelected { get { return __wIsSelected; } set { __wIsSelected = value; RaisePropertyChanged("wIsSelected"); } }
        private List<GetAgentSummary_BAmountByCurrCodeResult> __wSubList;
        public List<GetAgentSummary_BAmountByCurrCodeResult> wSubList { get { return __wSubList; } set { __wSubList = value; RaisePropertyChanged("wSubList"); } }
    }
}
