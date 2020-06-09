using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetVoucherLstRp : BaseRp {
        [DataMember]
        public List<GetVoucherLstResult> wLst { get; set; }
    }
}