using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetShiftHandoverDetailsRp : BaseListRp
    {

        [DataMember]
        public List<SetShiftHandoverDetailsResult> WLst { get; set; }
    }
}