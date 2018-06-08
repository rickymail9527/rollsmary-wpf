using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetTravelPackageTypeRt : BaseListRt {
        [DataMember]
        public List<SetTravelPackageTypeResult> pLst { get; set; }
    }
}