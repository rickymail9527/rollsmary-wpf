using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetNameCardRt : BaseListRt {
        [DataMember]
        public List<GetNameCardResult> pLst { get; set; }
    }
}
