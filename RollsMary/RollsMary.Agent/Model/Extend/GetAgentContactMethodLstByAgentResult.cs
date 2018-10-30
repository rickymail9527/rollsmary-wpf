using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Agent.AgentService {
    public partial class GetAgentContactMethodLstByAgentResult {

        private bool __IsShowEditBtn = false;
        public bool IsShowEditBtn {
            get { return __IsShowEditBtn; }
            set { __IsShowEditBtn = value; RaisePropertyChanged("IsShowEditBtn"); }
        }

        private bool __IsShowSaveBtn = false;
        public bool IsShowSaveBtn {
            get { return __IsShowSaveBtn; }
            set { __IsShowSaveBtn = value; RaisePropertyChanged("IsShowSaveBtn"); }
        }

        private DateTime? __wCrtDate = null;
        public DateTime? wCrtDate {            
            get {
                if (wCrtDt.Year <= 1900) {
                    return __wCrtDate;
                } else {
                    return  wCrtDt;
                }
            }            
        }

        private DateTime? __wUpdDate = null;
        public DateTime? wUpdDate{
            get {
                if (wUpdDt.Year <= 1900) {
                    return __wUpdDate;
                } else {
                    return wUpdDt;
                }
            }
        }
    }
}
