using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class GetBPlayIOURowIDRp : BaseListRp {

        [DataMember]
        public List<GetBPlayIOURowIDResult> wLst { get; set; }
    }
}