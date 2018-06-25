
using System;

namespace RollsMary.Queue.DataContext {
    public partial class GetApiLogQueueResult {
        private int __OrderPriority;
        /// <summary>
        /// (CASE WHEN pr.wPriority is null THEN 10 ELSE pr.wPriority END) + (wFailCnt/10)
        /// </summary>
        public int OrderPriority {
            get {
                return (wPriority) + (wFailCnt ?? 0 / 10);
            }
            set {
                __OrderPriority = value;
            }
        }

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
                return string.Format("A{0}_{1}_{2}", pCallTime, _dateShortStr, pRecordCount);
            }
            private set { }
        }

        public DateTime pStepAGetDataDateTime { get; set; }
        public DateTime pStepBAssignTaskDateTime { get; set; }
        public DateTime? pStepCStartDoingDateTime { get; set; }
        public DateTime? pStepDDoneDateTime { get; set; }

        public string pTaskKey { get; set; }

        public int pMaxThread { get; set; }

        public int pDataCnt { get; set; }

        public int pLastThreadRemainDataCnt { get; set; }

        public int pTotalDataCnt { get; set; }

        public int pNewTaskCount { get; set; }
        public int pEachSubTaskSize { get; set; }

        public int pTotalApiLogDataCnt { get; set; }

        public DateTime? pCurrApiLogDateTime { get; set; }

        public DateTime? pPrevApiLogDateTime { get; set; }


        public string pInclusiveKeyTypes { get; set; }

        public string pExclusiveKeyTypes { get; set; }
    }
}
