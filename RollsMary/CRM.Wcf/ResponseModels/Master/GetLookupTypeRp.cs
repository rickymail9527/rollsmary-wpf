using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetLookupTypeRp : BaseListRp
    {

        [DataMember]
        public List<GetLookupTypeResult> wLst { get; set; }
    }
}