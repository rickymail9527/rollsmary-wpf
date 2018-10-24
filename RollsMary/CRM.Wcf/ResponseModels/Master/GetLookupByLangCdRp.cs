using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetLookupByLangCdRp : BaseListRp
    {

        [DataMember]
        public List<GetLookupByLangCdResult> wLst { get; set; }
    }
}