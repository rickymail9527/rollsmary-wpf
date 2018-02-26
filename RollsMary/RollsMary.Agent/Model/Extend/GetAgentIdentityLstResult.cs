using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Agent.AgentService {
    public partial class GetAgentIdentityLstResult {
        private List<Option> __AgentIdentityOptLst = null;

        public bool wTypeEnabled {
            get { return RowID > 0 ? false : true; }
        }

        public List<Option> AgentIdentityOptLst {
            get {
                return __AgentIdentityOptLst ?? Func.Get_ValueSourceLineGrp("AG_ID_" + wDept, false);
            }
            set {
                __AgentIdentityOptLst = value;
                RaisePropertyChanged("AgentIdentityOptLst");
            }
        }
    }
}
