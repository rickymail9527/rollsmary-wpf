using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetRestaurantLstRp : BaseRp {
        [DataMember]
        public List<GetRestaurantLstResult> wLst { get; set; }
    }
}