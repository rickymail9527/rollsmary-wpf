using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetTaskSheetTypeLst_ShareRp : BaseListRp {
        [DataMember]
        public List<GetTaskSheetTypeLst_ShareResult> wLst { get; set; }
    }
}