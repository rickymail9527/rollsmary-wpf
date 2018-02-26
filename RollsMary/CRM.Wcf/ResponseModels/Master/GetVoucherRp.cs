using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetVoucherRp : BaseListRp {

        [DataMember]
        public List<GetVoucher_MasterResult> wLst { get; set; }
    }
}