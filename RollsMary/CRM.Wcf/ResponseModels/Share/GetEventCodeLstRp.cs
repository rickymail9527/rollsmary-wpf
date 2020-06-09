using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetEventCodeLstRp : BaseRp {
        [DataMember]
        public List<GetEventCodeLstForShareResult> wLst { get; set; }
    }
}