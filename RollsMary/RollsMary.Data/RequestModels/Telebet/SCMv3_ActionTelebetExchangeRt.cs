using RollsMary.Share.Models;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SCMv3_ActionTelebetExchangeRt : BaseRt {
        [DataMember]
        public long pAdmissionID { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }
        [DataMember]
        public long pAuthBy { get; set; }
        [DataMember]
        public long pRefRid { get; set; }

        [DataMember]
        public char pTryRun { get; set; }
    }
}
