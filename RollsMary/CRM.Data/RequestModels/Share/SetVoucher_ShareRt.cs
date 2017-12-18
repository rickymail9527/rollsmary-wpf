using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class SetVoucher_ShareRt : BaseListRt {

        [DataMember]
        public List<SetVoucherResult> pLst { get; set; }

    }
}