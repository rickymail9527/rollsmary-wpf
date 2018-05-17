using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class GetBPlayTranDtlInOutRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranDtlInOutResult> wLst { get; set; }
    }
}