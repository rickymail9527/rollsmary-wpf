using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranLstRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranLstResult> wLst { get; set; }
    }
}