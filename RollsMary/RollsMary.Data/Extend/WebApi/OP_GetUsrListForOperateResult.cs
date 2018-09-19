using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.WebApiContext {
    public partial class OP_GetUsrListForOperateResult {
        private DateTime? _wLastDutyDate;
        [DataMember]
        public DateTime? wLastDutyDate {
            get { return _wLastDutyDate; }
            set { _wLastDutyDate = value; }
        }

        private int? _wLastDutyShift;
        [DataMember]
        public int? wLastDutyShift {
            get { return _wLastDutyShift; }
            set { _wLastDutyShift = value; }
        }
    }
}
