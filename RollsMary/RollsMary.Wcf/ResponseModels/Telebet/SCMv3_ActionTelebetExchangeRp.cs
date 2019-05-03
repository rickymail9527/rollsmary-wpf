using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class SCMv3_ActionTelebetExchangeRp : BaseRp {
        [DataMember]
        public List<SCMv3_ActionTelebetExchangeResult> wLst { get; set; }

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public string pRtnCode { get; set; }

        [DataMember]
        public string pErrMessage { get; set; }

    }
}