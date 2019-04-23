using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.ReportService {
    public partial class GetReportGrpListResult {
        private string __title;
        public string Title {
            get { return __title; }
            set { __title = value; RaisePropertyChanged("Title"); }
        }

        private bool __IsExpanded = false;
        public bool IsExpanded {
            get { return __IsExpanded; }
            set { __IsExpanded = value; RaisePropertyChanged("IsExpanded"); }
        }
    }
}
