using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.TelebetContext;
namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class MTB_ActionTelebetExchangeRp : BaseRp {
        [DataMember]
        public List<MTB_ActionTelebetExchangeResult> wLst { get; set; }

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public string pRtnCode { get; set; }

        [DataMember]
        public string pErrMessage { get; set; }

    }
}
