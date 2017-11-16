using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetCustomerTelbV2Rp : BaseListRp {
        [DataMember]
        public List<GetCustomerTelbV2Result> wLst { get; set; }
    }
}