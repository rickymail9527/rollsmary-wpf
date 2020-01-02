using System;
using System.Runtime.Serialization;

namespace RollsMary.Share.Models.SMS {
    [DataContract]
    public class GetManualPendingSMSListDomainResult {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public DateTime? ActionDT { get; set; }
        [DataMember]
        public string Message { get; set; }
        [DataMember]
        public string Remark { get; set; }
        public GetManualPendingSMSListDomainResult(long pRowID, DateTime? pActionDT, string pMessage, string pRemark) {
            RowID = pRowID;
            ActionDT = pActionDT;
            Message = pMessage;
            Remark = pRemark;
        }
    }
}
