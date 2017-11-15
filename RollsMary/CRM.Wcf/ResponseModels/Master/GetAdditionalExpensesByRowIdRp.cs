using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetAdditionalExpensesByRowIdRp : BaseListRp {

        [DataMember]
        public List<GetAdditionalExpensesByRowId_MasterResult> wLst { get; set; }
    }
}