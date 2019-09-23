using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetProcessRollingCentreFundProcessingRt : BaseRt {

        [DataMember]
        public Char pTryRun { get; set; }

        [DataMember]
        public string pGUID { get; set; }

        [DataMember]
        public List<RollingCentreExchangeV2Model> pRollingXML { get; set; }

        [DataMember]
        public List<RollingCentreCheckOut_TransferV2Model> pTransferXML { get; set; }

        //[DataMember]
        //public List<RollingCentreChipIModel> pChipIXML { get; set; }

        //[DataMember]
        //public List<GetRollingCentreInOutResult> pTipsXML { get; set; }
    }
}



