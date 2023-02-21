using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetTransferCentreRollBackRt : BaseRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pRemark { get; set; }

        [DataMember]
        public string pRollBackGUID { get; set; }

        [DataMember]
        public char pTryRun { get; set; }

        [DataMember]
        public char pIsTransfer { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }
    }
}