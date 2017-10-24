using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetExpenseSubType_ShareRp : BaseListRp
    {

        [DataMember]
        public List<GetExpenseSubtypeResult> wLst { get; set; }
    }
}