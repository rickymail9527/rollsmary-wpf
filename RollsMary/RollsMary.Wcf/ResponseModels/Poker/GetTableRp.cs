using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetTableRp : BaseListRp {
        [DataMember]
        public List<GetTableResult> wLst { get; set; }
    }
}