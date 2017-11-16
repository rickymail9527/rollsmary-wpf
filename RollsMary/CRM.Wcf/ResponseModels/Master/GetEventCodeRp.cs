using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
        [DataContract]
    public class GetEventCodeRp : BaseListRp
    {

        [DataMember]
        public List<GetEventCodeResult> wLst { get; set; }
    }
}