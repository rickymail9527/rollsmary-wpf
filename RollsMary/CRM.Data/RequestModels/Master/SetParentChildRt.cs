using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetParentChildRt : BaseListRt {

        [DataMember]
        public List<SetParentChildResult> pLst { get; set; }
        

    }
}