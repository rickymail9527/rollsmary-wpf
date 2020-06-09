using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetTaskSheetTypeForOptionRp : BaseRp {
        [DataMember]
        public List<GetTaskSheetTypeForOption_MasterResult> wLst { get; set; }
    }
}