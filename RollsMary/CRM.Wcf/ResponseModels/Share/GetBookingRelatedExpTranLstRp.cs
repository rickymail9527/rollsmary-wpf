using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetBookingRelatedExpTranLstRp : BaseListRp {
        [DataMember]
        public List<GetBookingRelatedExpTranLstResult> wLst { get; set; }
    }
}