using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetSpaDetailRp : BaseListRp
    {

        [DataMember]
        public List<SetSpaDetailResult> WLst { get; set; }
    }
}