using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetExpenseTypeRp : BaseListRp {

        [DataMember]
        public List<GetExpenseType_MasterResult> wLst { get; set; }
    }
}