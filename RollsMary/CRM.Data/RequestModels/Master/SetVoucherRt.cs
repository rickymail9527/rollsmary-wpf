using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetVoucherRt : BaseListRt {

        [DataMember]
        public List<SetVoucherResult> pLst { get; set; }

    }
}