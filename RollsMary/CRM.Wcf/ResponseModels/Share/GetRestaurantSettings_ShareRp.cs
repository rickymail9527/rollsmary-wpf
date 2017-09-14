using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetRestaurantSettings_ShareRp : BaseListRp {
        [DataMember]
        public List<GetRestaurantSettings_ShareResult> wLst { get; set; }
    }
}