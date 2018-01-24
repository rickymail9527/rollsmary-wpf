using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetPersonRelationshipRp : BaseListRp
    {

        [DataMember]
        public List<GetPersonRelationshipResult> wLst { get; set; }
    }
}