using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetVoucherRp : BaseListRp {

        [DataMember]
        public List<SetVoucherResult> wLst { get; set; }
    }
}