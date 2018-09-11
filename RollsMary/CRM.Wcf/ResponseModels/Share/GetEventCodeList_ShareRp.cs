using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetEventCodeList_ShareRp : BaseListRp
    {
        [DataMember]
        public List<GetEventCodeListResult> wLst { get; set; }
    }
}