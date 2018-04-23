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
                var _type = "AG_ID_" + wDept;

                return __AgentIdentityOptLst ?? Func.Get_ValueSourceLineGrp(_type.Length > 15 ? _type.Substring(0, 15) : _type, false);
            }
            set {
                __AgentIdentityOptLst = value;
                RaisePropertyChanged("AgentIdentityOptLst");
            }
        }
    }
}
