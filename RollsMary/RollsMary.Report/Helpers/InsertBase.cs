using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.Helpers {
    public abstract class InsertBase {
        public string wParamName { get; set; }
        public string wDesc { get; set; }
        public string wTextBlock { get; set; }
        public bool wIsDisable { get; set; }
    }
}
