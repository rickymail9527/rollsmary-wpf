using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    public class GetTaskSheetUsr_ShareRp : BaseListRp {
        [DataMember]
        public List<SetTaskSheetUsrResult> wLst { get; set; }
    }
}