using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetParentChildRp : BaseListRp {

        [DataMember]
        public List<SetParentChildResult> wLst { get; set; }
    }
}