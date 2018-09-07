using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetPersonRp : BaseListRp {

        [DataMember]
        public List<GetPerson_MasterResult> wLst { get; set; }
    }
}