using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetCardCodeRp : BaseListRp {
        [DataMember]
        public List<GetCardCodeResult> wLst { get; set; }
    }
}