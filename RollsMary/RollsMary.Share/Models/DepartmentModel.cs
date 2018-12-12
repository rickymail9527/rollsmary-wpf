using System;

namespace RollsMary.Share.Models {

    public class DepartmentModel {
        public long RowID { get; set; }

        public string wCode { get; set; }

        public string wCName { get; set; }

        public string wEName { get; set; }

        public string wDescr { get; set; }

        public DateTime wCreateDate { get; set; }

        public string wUserLineGrp { get; set; }

        public long wSeqNo { get; set; }

        public char wIsRealDept { get; set; }

        public char wIsForAgentRemark { get; set; }
        public string wDeptCode_CRM { get; set; }
    }
}