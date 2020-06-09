using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetCompanyLineGrpLstRp : BaseRp {
        [DataMember]
        public List<GetCompanyLineGrpLstResult> wLst { get; set; }
    }
}