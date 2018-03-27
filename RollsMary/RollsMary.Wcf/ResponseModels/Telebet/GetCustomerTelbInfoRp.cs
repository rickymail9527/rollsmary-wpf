using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetCustomerTelbInfoRp : BaseListRp {
        [DataMember]
        public List<GetCustomerTelbInfoResult> wLst { get; set; }
    }
}