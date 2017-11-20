using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetNameCardRp : BaseListRp {
        [DataMember]
        public List<GetNameCardResult> wLst { get; set; }
    }
}