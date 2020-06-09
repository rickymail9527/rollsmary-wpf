using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetVoucherRp : BaseRp {
        [DataMember]
        public List<SetVoucherResult> wLst { get; set; }
    }
}