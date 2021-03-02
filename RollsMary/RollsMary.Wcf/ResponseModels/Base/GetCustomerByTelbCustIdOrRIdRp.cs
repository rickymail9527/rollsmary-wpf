using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetCustomerByTelbCustIdOrRIdRp : BaseListRp {
        [DataMember]
        public List<GetCustomerByTelbCustIdOrRIdResult> wLst { get; set; }
    }
}