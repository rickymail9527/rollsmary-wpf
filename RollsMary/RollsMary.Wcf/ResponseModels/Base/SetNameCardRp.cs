using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class SetNameCardRp : BaseListRp {
        [DataMember]
        public List<SetNameCardResult> wLst { get; set; }
    }
}