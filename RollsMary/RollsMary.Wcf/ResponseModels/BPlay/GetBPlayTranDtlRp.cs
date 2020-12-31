using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class GetBPlayTranDtlRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranDtlResult> wLst { get; set; }
    }
}