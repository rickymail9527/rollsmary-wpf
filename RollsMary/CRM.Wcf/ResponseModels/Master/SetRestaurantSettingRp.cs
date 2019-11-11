using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetRestaurantSettingRp : BaseListRp {
        [DataMember]
        public List<SetRestaurantSettingResult> rLst { get; set; }
    }
}