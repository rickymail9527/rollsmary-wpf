using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {

    [DataContract]
    public class GetBPlayCommRp : BaseListRp {

        [DataMember]
        public List<GetBPlayCommResult> wLst { get; set; }
    }
}