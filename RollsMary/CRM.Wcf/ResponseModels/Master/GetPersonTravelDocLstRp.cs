using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetPersonTravelDocLstRp : BaseRp {
        [DataMember]
        public List<GetPersonTravelDocLstResult> wLst { get; set; }
    }
}