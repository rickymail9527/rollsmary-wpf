using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingCentreCheckOutRt : BaseRt {

        [DataMember]
        public Char pTryRun { get; set; }

        [DataMember]
        public string pGUID { get; set; }

        [DataMember]
        public List<RollingCentreCheckOutModel> pRollingXML { get; set; }

        [DataMember]
        public List<RollingCentreCheckOut_TransferModel> pTransferXML { get; set; }


    }
}



