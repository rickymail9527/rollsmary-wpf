using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetRestaurantSettingByNameRp : BaseListRp {
        [DataMember]
        public List<GetRestaurantSettingByName_MasterResult> wLst { get; set; }
    }
}