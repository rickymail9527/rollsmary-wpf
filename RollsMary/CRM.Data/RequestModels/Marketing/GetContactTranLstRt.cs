using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetContactTranLstRt : BaseListRt {
        [DataMember]
        public string pDeptCd { get; set; } = "";
        [DataMember]
        public string pCategoryCd { get; set; } = "";
        [DataMember]
        public string pContactStatus { get; set; } = "";
        [DataMember]
        public DateTime? pFromDateTime { get; set; } = null;
        [DataMember]
        public DateTime? pToDateTime { get; set; } = null;
        [DataMember]
        public string pUpdBy { get; set; } = "";
        [DataMember]
        public string pAgentCodeIn { get; set; } = "";
        [DataMember]
        public long pUsrRid { get; set; } = 0;

    }
}
