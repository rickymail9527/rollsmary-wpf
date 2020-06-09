using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetRestaurantRp : BaseRp {
        [DataMember]
        public List<SetRestaurantResult> rLst { get; set; }
    }
}