using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetCounterRollingCheckOutRt : BaseRt {

        [DataMember]
        public Char pTryRun { get; set; }

        [DataMember]
        public Char pIsTransfer { get; set; }

        [DataMember]
        public string pGUID { get; set; }

        [DataMember]
        public List<CounterRollingCheckOutModel> pRollingXML { get; set; }

        [DataMember]
        public TransferModel pTransferXML { get; set; }
    }
}



