using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    public class GetTaskSheetUsrLstRp : BaseListRp {
        [DataMember]
        public List<GetTaskSheetUsrLstResult> wLst { get; set; }
    }
}