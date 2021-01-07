using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetDepositByRefNoRp : BaseListRp {
        [DataMember]
        public List<GetDepositByRefNoResult> wLst { get; set; }
    }
}
