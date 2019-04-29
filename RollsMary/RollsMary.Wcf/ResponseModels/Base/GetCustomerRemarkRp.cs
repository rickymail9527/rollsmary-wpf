using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetCustomerRemarkRp : BaseListRp {
        [DataMember]
        public List<GetCustomerRemarkResult> wLst { get; set; }
    }
}