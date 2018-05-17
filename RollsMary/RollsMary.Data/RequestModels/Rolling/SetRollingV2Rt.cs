using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingV2Rt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pBatchGuid { get; set; }

        [DataMember]
        public List<RollingCentreChipIModel> pRollingXML { get; set; }

        [DataMember]
        public List<RollingCentreChipIDtlModel> pRollingDtlXML { get; set; }


    }
}



