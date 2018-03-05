using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class GetAddressListRp : BaseListRp {

        [DataMember]
        public List<GetAddressListResult> wLst { get; set; }
    }
}