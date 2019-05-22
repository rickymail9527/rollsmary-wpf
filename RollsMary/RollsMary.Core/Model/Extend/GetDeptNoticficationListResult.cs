using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Core.CoreService {
    public partial class GetDeptNoticficationListResult {
        private bool __MarkDone;

        public bool MarkDone {
            get { return __MarkDone; }
            set {
                __MarkDone = value; RaisePropertyChanged("MarkDone");
            }
        }
    }
}
