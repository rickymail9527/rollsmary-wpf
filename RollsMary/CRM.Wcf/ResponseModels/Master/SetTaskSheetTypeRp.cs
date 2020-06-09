using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetTaskSheetTypeRp : BaseRp {
        [DataMember]
        public List<SetTaskSheetTypeResult> wLst { get; set; }
    }
}