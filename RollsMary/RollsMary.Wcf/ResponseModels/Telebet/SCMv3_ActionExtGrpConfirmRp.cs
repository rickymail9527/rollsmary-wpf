using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class SCMv3_ActionExtGrpConfirmRp : BaseRp {
        [DataMember]
        public List<SCMv3_ActionExtGrpConfirmResult> wLst { get; set; }

        [DataMember]
        public string pUUID { get; set; }
    }
}