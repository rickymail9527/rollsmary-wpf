
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {
    [DataContract]
    public class GetSMSCustwinlossOpenRt : BaseSMSRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pCompNo { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
