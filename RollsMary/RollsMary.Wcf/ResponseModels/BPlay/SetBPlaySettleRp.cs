using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class SetBPlaySettleRp : BaseListRp {

        [DataMember]
        public List<SetBPlaySettleResult> wLst { get; set; }
    }
}