using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingCentreRtnCurrRt : BaseRt {
        [DataMember]
        public string pBatchGuid { get; set; }

        [DataMember]
        public Char pTryRun { get; set; }

        [DataMember]
        public string pGUID { get; set; }
        
        [DataMember]
        public List<RollingCentreRtnCurr_TransferModel> pTransferXML { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public long? pAuthBy { get; set; }


    }
}



