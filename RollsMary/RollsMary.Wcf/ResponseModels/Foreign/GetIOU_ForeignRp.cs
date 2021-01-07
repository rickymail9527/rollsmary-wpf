using RollsMary.Data.DataContext.ForeignDataContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class GetIOU_ForeignRp : BaseListRp {

        [DataMember]
        public List<GetIOU_ForeignResult> wLst { get; set; }
    }
}