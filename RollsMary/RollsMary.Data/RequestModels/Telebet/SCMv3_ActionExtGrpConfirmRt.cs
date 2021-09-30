using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SCMv3_ActionExtGrpConfirmRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRID { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }

        [DataMember]
        public char pTryRun { get; set; }
    }
}
