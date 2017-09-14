using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetUnqualifiedLst_ShareRt : BaseListRt {
        [DataMember]
        public string pDeptCd { get; set; }
        [DataMember]
        public string pUnqualifiedType { get; set; }
        [DataMember]
        public string pReason { get; set; }
        [DataMember]
        public DateTime? pFromDate { get; set; }
        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pUnqualifiedStatus { get; set; }


    }
}
