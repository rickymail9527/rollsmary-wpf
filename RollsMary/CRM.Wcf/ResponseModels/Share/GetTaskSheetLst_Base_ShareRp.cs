using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetTaskSheetLst_Base_ShareRp : BaseListRp {
        [DataMember]
        public List<GetTaskSheetLst_BaseResult> wLst { get; set; }
    }
}