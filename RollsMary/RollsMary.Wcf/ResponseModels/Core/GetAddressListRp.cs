using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    public class GetAddressListRp : BaseListRp {

        [DataMember]
        public List<GetAddressListResult> wLst { get; set; }
    }
}