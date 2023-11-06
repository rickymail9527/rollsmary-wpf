using System;
using System.Collections.Generic;
using System.Runtime.Serialization;
using CRM.Data.DataContext.MasterDataContext;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetWorkLogRp : BaseListRp {
        [DataMember]
        public List<GetTaskSheetLstResult> wLst { get; set; }
    }
}