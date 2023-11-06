using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetHotel_ShareRp : BaseListRp {

        [DataMember]
        public List<GetHotel_ShareResult> wLst { get; set; }
    }
}