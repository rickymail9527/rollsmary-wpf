using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetPersonMemberCardRp : BaseListRp
    {

        [DataMember]
        public List<GetPersonMemberCardResult> wLst { get; set; }
    }
}