using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetGroupMarkerTradeRt : BaseRt {

        [DataMember]
        public long pRowID;

        [DataMember]
        public int pCompNo;

        [DataMember]
        public char pTryRun;

        [DataMember]
        public long pUpdBy;

        [DataMember]
        public long pAuthBy;
    }
}