using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetDocumentByRowIDRp : BaseListRp {

        [DataMember]
        public List<GetDocumentByRowID_MasterResult> wLst { get; set; }
    }
}