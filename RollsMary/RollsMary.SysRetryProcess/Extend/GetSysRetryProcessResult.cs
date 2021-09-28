using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SysRetryProcess.DataContext {
    public partial class GetSysRetryProcessResult {
        public string pTaskKey { get; set; }

        public int pMaxThread { get; set; }

        public int pDataCnt { get; set; }

        public int pLastThreadRemainDataCnt { get; set; }

        public int pTotalDataCnt { get; set; }

        public int pNewTaskCount { get; set; }
        public int pEachSubTaskSize { get; set; }

        public int pTotalSysRetryProcessDataCnt { get; set; }

        public DateTime? pCurrSysRetryProcessDateTime { get; set; }

        public DateTime? pPrevSysRetryProcessDateTime { get; set; }


        public string pInclusiveKeyTypes { get; set; }

        public string pExclusiveKeyTypes { get; set; }
    }
}
