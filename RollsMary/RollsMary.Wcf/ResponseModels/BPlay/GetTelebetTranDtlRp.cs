using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetTelebetTranDtlRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranDtlResult> wLst { get; set; }
    }
}