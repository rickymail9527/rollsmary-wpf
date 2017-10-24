using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetExpenseType_ShareRp : BaseListRp {

        [DataMember]
        public List<GetExpenseType_ShareResult> wLst { get; set; }
    }
}