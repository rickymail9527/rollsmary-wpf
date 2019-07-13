using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetPersonTravelDocRp : BaseListRp {

        [DataMember]
        public List<GetPersonTravelDoc_MasterResult> wLst { get; set; }
    }
}