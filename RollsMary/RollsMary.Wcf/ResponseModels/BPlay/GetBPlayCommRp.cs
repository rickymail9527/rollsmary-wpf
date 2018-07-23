using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class GetBPlayCommRp : BaseListRp {

        [DataMember]
        public List<GetBPlayCommResult> wLst { get; set; }
    }
}