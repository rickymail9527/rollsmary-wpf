using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranLst_TelebetRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranLst_TelebetResult> wLst { get; set; }
    }
}