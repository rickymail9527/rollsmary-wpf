using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetTransferCentreRt : BaseRt {

        [DataMember]
        public TransferModel pTransferModel { get; set; }

        [DataMember]
        public Char pTryRun { get; set; }

        [DataMember]
        public string pGUID { get; set; }

        [DataMember]
        public TransferModelExtend pTransferModelExtend { get; set; }
    }
}