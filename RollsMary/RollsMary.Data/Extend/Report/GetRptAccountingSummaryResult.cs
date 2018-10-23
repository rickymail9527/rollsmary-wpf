using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.ReportContext {
    public partial class GetRptAccountingSummaryResult {
        private string _wYearMth;
        [DataMember]
        public string wYearMth {
            get {
                if (_wYearMth == null)
                    this._wYearMth = wDate.ToString(Share.Global.Constants.ConstantString.STR_DATE_YEARMTH);
                return _wYearMth;
            }
            set { this._wYearMth = value; }
        }

        private decimal _wTargetAmt;
        [DataMember]
        public decimal wTargetAmt {
            get {
                return _wTargetAmt;
            }

            set {
                _wTargetAmt = value;
            }
        }
    }
}
