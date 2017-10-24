using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetPassengerDetailListByType_ShareRp : BaseListRp {
        [DataMember]
        public List<GetPassengerDetailListByType_ShareResult> wLst { get; set; }
    }
}