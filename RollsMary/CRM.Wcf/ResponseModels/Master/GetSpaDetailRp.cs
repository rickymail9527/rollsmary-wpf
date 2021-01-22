using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetSpaDetailRp:BaseListRp
    {

        [DataMember]
        public List<GetSpaDetailResult> WLst { get; set; }
    }
}