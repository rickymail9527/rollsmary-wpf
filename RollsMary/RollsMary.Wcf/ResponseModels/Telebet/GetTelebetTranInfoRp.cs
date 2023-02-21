using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranInfoRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranInfoResult> wLst { get; set; }
    }
}