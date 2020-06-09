using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetWorkLogLstRp : BaseRp {
        [DataMember]
        public List<GetTaskSheetLstResult> wLst { get; set; }
    }
}