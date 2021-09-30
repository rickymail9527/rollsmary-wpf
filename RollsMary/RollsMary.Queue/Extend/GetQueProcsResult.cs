
using System;

namespace RollsMary.Queue.DataContext {
    public partial class GetQueProcsResult {
        public int pCallTime { get; set; }
        public int pRecordCount { get; set; }
        /// <summary>
        /// 僅用于Check數據
        /// </summary>
        public int pShowOrder { get; set; }
        /// <summary>
        /// 用于標記是同一次Get到的Record
        /// </summary>
        public string pRecordGroup {
            get {
                string _dateShortStr = string.Format("{0:HHmmss}", pStepAGetDataDateTime);
                return string.Format("Q{0}_{1}_{2}", pCallTime,  _dateShortStr, pRecordCount);
            }
            private set { }
        }

        public DateTime pStepAGetDataDateTime { get; set; }
        public DateTime pStepBAssignTaskDateTime { get; set; }
        public DateTime? pStepCStartDoingDateTime { get; set; }
        public DateTime? pStepDDoneDateTime { get; set; }

    }
}
