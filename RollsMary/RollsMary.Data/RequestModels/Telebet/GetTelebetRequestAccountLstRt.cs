using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetRequestAccountLstRt : BaseListRt {
        [DataMember]
        public DateTime? pFormDate { get; set; }
        [DataMember]
        public DateTime? pToDate { get; set; }
        [DataMember]
        public string pFirstName { get; set; }
        [DataMember]
        public string pAddress { get; set; }
        [DataMember]
        public string pTelbDialCode { get; set; }
        [DataMember]
        public string pTelbTel { get; set; }
        [DataMember]
        public string pApprovedStatus { get; set; }
        [DataMember]
        public string pWorldCheckStatus { get; set; }
        [DataMember]
        public string pRecStatus { get; set; }
    }
}

