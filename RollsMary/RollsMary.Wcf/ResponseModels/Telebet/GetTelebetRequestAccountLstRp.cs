using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetRequestAccountLstRp : BaseListRp {
        [DataMember]
        public List<GetTelebetRequestAccountLstResult> wLst { get; set; }
    }
}