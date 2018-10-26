using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetFundOutRt : BaseRt {
        [DataMember]
        public int pMainCompNo { get; set; }

        [DataMember]
        public long pSession { get; set; }

        [DataMember]
        public long pUpdateBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }

        [DataMember]
        public long pRefRid { get; set; }

        [DataMember]
        public char pTryRun { get; set; }

    }
}
