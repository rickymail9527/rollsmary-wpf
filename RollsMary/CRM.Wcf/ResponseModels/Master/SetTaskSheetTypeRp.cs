using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetTaskSheetTypeRp : BaseListRp {
        [DataMember]
        public List<SetTaskSheetTypeResult> WLst { get; set; }
    }
}