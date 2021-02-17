using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingCentreExchangeV2Rt : BaseRt {

        [DataMember]
        public Char pTryRun { get; set; }

        [DataMember]
        public string pGUID { get; set; }

        [DataMember]
        public List<RollingCentreExchangeModel> pRollingXML { get; set; }

        [DataMember]
        public List<RollingCentreExchange_TransferModel> pTransferXML { get; set; }

        //[DataMember]
        //public List<RollingCentreChipIModel> pChipIXML { get; set; }

        //[DataMember]
        //public List<GetRollingCentreInOutResult> pTipsXML { get; set; }
    }
}



