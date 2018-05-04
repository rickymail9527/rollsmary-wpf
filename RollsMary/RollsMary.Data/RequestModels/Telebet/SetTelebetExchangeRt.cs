using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetExchangeRt : BaseRt {


        [DataMember]
        public long pSessionID { get; set; }

        [DataMember]
        public long pUpdateBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }

        [DataMember]
        public char pTryRun { get; set; }
    }
}
