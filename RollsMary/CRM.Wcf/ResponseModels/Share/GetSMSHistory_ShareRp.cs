using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetSMSHistory_ShareRp : BaseListRp {

        [DataMember]
        public List<GetSMSHistoryResult> wLst { get; set; }
    }
}