using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetShiftDetailsRp : BaseListRp
    {

        [DataMember]
        public List<SetShiftDetailsResult> WLst { get; set; }
    }
}