using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetChipListRp : BaseRp {

        [DataMember]
        public List<GetChipResult> wLst { get; set; }
    }
}