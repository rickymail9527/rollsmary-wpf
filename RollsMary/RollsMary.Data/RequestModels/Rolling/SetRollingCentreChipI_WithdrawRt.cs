
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingCentreChipI_WithdrawRt : BaseRt {

        [DataMember]
        public Char pTryRun { get; set; }

        [DataMember]
        public string pGUID { get; set; }

        [DataMember]
        public List<RollingCentreChipIModel> pRollingXML { get; set; }

        [DataMember]
        public List<RollingCentreChipIDtlModel> pRollingDtlXML { get; set; }

        [DataMember]
        public long pPitTranRequestRefRID { get; set; }

        [DataMember]
        public long pPitTranRequestRID { get; set; }

    }
}



