using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetIOURefNoRp : BaseListRp {
        [DataMember]
        public List<GetIOURefNoResult> wLst { get; set; }
        [DataMember]
        public string wType { get; set; }
    }
}
