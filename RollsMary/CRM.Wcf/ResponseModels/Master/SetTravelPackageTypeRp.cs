using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetTravelPackageTypeRp : BaseListRp {

        [DataMember]
        public List<SetTravelPackageTypeResult> WLst { get; set; }
    }
}