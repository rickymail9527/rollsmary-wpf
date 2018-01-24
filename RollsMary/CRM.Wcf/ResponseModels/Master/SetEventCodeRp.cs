using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetEventCodeRp : BaseListRp
    {

        [DataMember]
        public List<SetEventCodeResult> WLst { get; set; }
    }
}