using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetShiftRollingAmt_GetOperationCounterBalAuditRt: BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pExcludeAgentCodeIn { get; set; }
    }
}
