using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetCustomerMemberClub_CompanyRp : BaseListRp {
        [DataMember]
        public List<GetCustomerMemberClub_CompanyResult> wLst { get; set; }
    }
}