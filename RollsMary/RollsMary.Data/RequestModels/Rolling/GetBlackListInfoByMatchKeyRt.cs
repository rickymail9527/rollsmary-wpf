using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class GetBlackListInfoByMatchKeyRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pLogType { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pCustFromDB { get; set; }
        [DataMember]
        public long? pCustomerRID { get; set; }
        [DataMember]
        public string pCustName { get; set; }
        [DataMember]
        public string pCustIDNo { get; set; }
        [DataMember]
        public DateTime? pCustBirthDate { get; set; }

    }

}
