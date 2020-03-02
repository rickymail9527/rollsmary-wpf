using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranPlayTypeInfoListRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranPlayTypeInfoListResult> wLst { get; set; }
    }
}