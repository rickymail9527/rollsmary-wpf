using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetTaskSheetUsrRp : BaseRp {
        [DataMember]
        public List<SetTaskSheetUsrResult> wLst { get; set; }
    }
}