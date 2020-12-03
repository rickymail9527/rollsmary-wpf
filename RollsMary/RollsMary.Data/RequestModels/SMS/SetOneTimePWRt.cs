using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {
    [DataContract]
    public class SetOneTimePWRt : BaseSMSListRt {
        [DataMember]
        public string pDialCode { get; set; }

        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public long pRequestID { get; set; }

        [DataMember]
        public string pOneTimePassword { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
