using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetTaskSheetTypeRt : BaseListRt {
        [DataMember]
        public List<SetTaskSheetTypeResult> pLst { get; set; }
    }
}
