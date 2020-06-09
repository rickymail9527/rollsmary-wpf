using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetTaskSheetUsrLstRp : BaseRp {
        [DataMember]
        public List<GetTaskSheetUsrLstResult> wLst { get; set; }
    }
}