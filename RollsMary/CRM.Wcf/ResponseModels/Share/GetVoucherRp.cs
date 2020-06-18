using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetVoucherRp : BaseRp {
        [DataMember]
        public List<GetVoucherResult> wLst { get; set; }
    }
}